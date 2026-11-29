import 'dart:async';

import 'package:PiliPlus/common/widgets/image/network_img_layer.dart';
import 'package:PiliPlus/http/loading_state.dart';
import 'package:PiliPlus/http/video.dart';
import 'package:PiliPlus/models/common/video/video_type.dart';
import 'package:PiliPlus/models/shorts_video.dart';
import 'package:PiliPlus/models/video/play/url.dart';
import 'package:PiliPlus/pages/shorts/controller.dart';
import 'package:PiliPlus/utils/shorts_gate.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/utils/video_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:media_kit_video/media_kit_video.dart';

/// 单条 Shorts：竖向铺满、自动播放、上下滑由外层 PageView 负责。
///
/// 播放前再确认一次服务端 dimension（第二道闸），播放后用 libmpv 的
/// display dimensions 再确认一次（第三道闸）。任何一道判横屏就踢出列表。
class ShortsItem extends StatefulWidget {
  const ShortsItem({
    super.key,
    required this.video,
    required this.isActive,
    required this.onReject,
    required this.controller,
  });

  final ShortsVideo video;
  final bool isActive;
  final void Function(String bvid, {String? reason}) onReject;
  final ShortsController controller;

  @override
  State<ShortsItem> createState() => _ShortsItemState();
}

class _ShortsItemState extends State<ShortsItem> {
  Player? _player;
  VideoController? _videoController;
  StreamSubscription? _sub;
  bool _preparing = false;
  bool _failed = false;
  String _status = '准备中…';
  bool _rejected = false;

  @override
  void initState() {
    super.initState();
    if (widget.isActive) _prepare();
  }

  @override
  void didUpdateWidget(covariant ShortsItem old) {
    super.didUpdateWidget(old);
    if (widget.video.bvid != old.video.bvid) {
      _teardown();
      _rejected = false;
      if (widget.isActive) _prepare();
    } else if (widget.isActive != old.isActive) {
      if (widget.isActive) {
        _prepare();
      } else {
        _teardown();
      }
    }
  }

  @override
  void dispose() {
    _teardown();
    super.dispose();
  }

  void _teardown() {
    _sub?.cancel();
    _sub = null;
    _videoController = null;
    final p = _player;
    _player = null;
    try {
      p?.dispose();
    } catch (_) {}
  }

  void _reject(String reason) {
    if (_rejected) return;
    _rejected = true;
    _teardown();
    widget.onReject(widget.video.bvid, reason: reason);
  }

  /// 服务端权威尺寸 + 播放地址。
  Future<void> _prepare() async {
    if (_preparing || _player != null || _rejected) return;
    _preparing = true;
    _failed = false;
    if (mounted) setState(() => _status = '确认竖屏…');

    try {
      // ① 服务端 dimension 二次确认 —— 白名单，失败即踢出
      final intro = await VideoHttp.videoIntro(bvid: widget.video.bvid);
      final detail = switch (intro) {
        Success(:final response) => response,
        _ => null,
      };
      if (detail == null || !ShortsGate.isVerticalDetail(detail)) {
        _reject('服务端尺寸不是竖屏');
        return;
      }
      final cid = detail.cid ?? widget.video.cid;
      if (cid == null) {
        _reject('缺少 cid');
        return;
      }

      if (!mounted) return;
      setState(() => _status = '取流中…');

      // ② 优先 /x/tv/playurl（durl 是带音频的 mp4 直链）；
      //    失败再回退 wbi/playurl 的 dash 视频轨。
      String? url = await _fetchTvUrl(cid);
      url ??= await _fetchDashUrl(cid);
      if (url == null || url.isEmpty) {
        _reject('取不到播放地址');
        return;
      }

      // ③ 真播放
      final player = await Player.create();
      final controller = await VideoController.create(player);
      if (!mounted || !widget.isActive || _rejected) {
        try {
          player.dispose();
        } catch (_) {}
        return;
      }
      _player = player;
      _videoController = controller;
      await player.open(Media(url));
      try {
        await player.play();
      } catch (_) {}

      // ④ 运行时尺寸闸：libmpv 给出真实显示宽高后再判一次
      _sub = player.stream.videoParams.listen((_) => _checkRuntime());
      _checkRuntime();
      if (mounted) setState(() => _status = '');
    } catch (e) {
      if (mounted) {
        setState(() {
          _failed = true;
          _status = '播放失败：$e';
        });
      }
    } finally {
      _preparing = false;
    }
  }

  Future<String?> _fetchTvUrl(int cid) async {
    try {
      final res = await VideoHttp.tvPlayUrl(
        cid: cid,
        objectId: widget.video.aid,
        playurlType: 1,
        qn: 64,
      );
      return switch (res) {
        Success(:final response) => _pickUrl(response),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  Future<String?> _fetchDashUrl(int cid) async {
    try {
      final res = await VideoHttp.videoUrl(
        bvid: widget.video.bvid,
        cid: cid,
        qn: 64,
        tryLook: false,
        videoType: VideoType.ugc,
      );
      return switch (res) {
        Success(:final response) => _pickUrl(response),
        _ => null,
      };
    } catch (_) {
      return null;
    }
  }

  String? _pickUrl(PlayUrlModel data) {
    final durl = data.durl;
    if (durl != null && durl.isNotEmpty) {
      final urls = durl.first.playUrls;
      if (urls.isNotEmpty) return VideoUtils.getCdnUrl(urls);
    }
    final videos = data.dash?.video;
    if (videos != null && videos.isNotEmpty) {
      final urls = videos.first.playUrls;
      if (urls.isNotEmpty) return VideoUtils.getCdnUrl(urls);
    }
    return null;
  }

  void _checkRuntime() {
    final player = _player;
    if (player == null || _rejected) return;
    try {
      final state = player.state;
      if (state.track.video.id == 'no') return;
      final p = state.videoParams;
      final w = p.dw ?? p.w ?? 0;
      final h = p.dh ?? p.h ?? 0;
      if (ShortsGate.isLandscapeRuntime(w, h)) {
        _reject('实际画面是横屏 ${w}x$h');
      }
    } catch (_) {}
  }

  Future<void> _openDetail() async {
    var cid = widget.video.cid;
    if (cid == null) {
      final res = await VideoHttp.videoIntro(bvid: widget.video.bvid);
      cid = switch (res) {
        Success(:final response) => response.cid,
        _ => null,
      };
    }
    if (cid == null) {
      SmartDialog.showToast('取不到 cid，暂时无法打开详情页');
      return;
    }
    Get.toNamed('/videoV', arguments: <String, dynamic>{
      'aid': widget.video.aid,
      'bvid': widget.video.bvid,
      'cid': cid,
      'cover': widget.video.cover,
      'title': widget.video.title,
      'videoType': VideoType.ugc,
      'isVertical': true,
      'heroTag': 'shorts_${widget.video.bvid}',
      'shortsForceDetail': true,
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vc = _videoController;
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // 封面/兜底底图
          if (widget.video.cover.isNotEmpty)
            Positioned.fill(
              child: Opacity(
                opacity: 0.35,
                child: NetworkImgLayer(
                  src: widget.video.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              ),
            ),
          // 视频纹理
          if (vc != null)
            Positioned.fill(
              child: FittedBox(
                fit: BoxFit.contain,
                clipBehavior: Clip.hardEdge,
                child: SimpleVideo(controller: vc, fill: Colors.black),
              ),
            ),
          // 底部渐变，保证文字可读
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0x33000000),
                    Colors.transparent,
                    Colors.transparent,
                    Color(0x99000000),
                  ],
                  stops: <double>[0, 0.22, 0.62, 1],
                ),
              ),
            ),
          ),
          if (_status.isNotEmpty)
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!_failed)
                    const SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  const SizedBox(height: 10),
                  Text(
                    _status,
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  if (_failed)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: TextButton(
                        onPressed: () {
                          _teardown();
                          _failed = false;
                          _prepare();
                        },
                        child: const Text('重试'),
                      ),
                    ),
                ],
              ),
            ),
          // 右侧操作列
          Positioned(
            right: 14,
            bottom: 96,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                _action(Icons.open_in_new, '详情页', () => _openDetail()),
                const SizedBox(height: 18),
                _action(Icons.content_copy_outlined, '复制链接', () {
                  Utils.copyText(
                      'https://www.bilibili.com/video/${widget.video.bvid}');
                }),
                const SizedBox(height: 18),
                _action(Icons.refresh_outlined, '换一批', () {
                  widget.controller.refresh();
                }),
              ],
            ),
          ),
          // 底部信息
          Positioned(
            left: 16,
            right: 84,
            bottom: 32,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  widget.video.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${widget.video.bvid} · 已确认竖屏',
                  style: TextStyle(
                    color: theme.colorScheme.primaryContainer,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _action(IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }
}
