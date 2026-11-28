import 'dart:async';

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:media_kit_video/media_kit_video.dart' show VideoController;

/// 视频纹理渲染。
///
/// 这是 media-kit fork `simple_video_texture.dart` 的本地修复版，
/// 类名 / 构造参数 / 行为与原版保持一致，只是修掉首帧黑屏。
///
/// ── 上游 bug（自 PiliNara 继承）──────────────────────────────
/// 原版 `SimpleVideoState._visible` 只在 `initState` 读一次
/// `player.state.width/height`，之后仅靠 `player.stream.size` 翻转，
/// 且翻转时只调用 `rect.notifyListeners()` 而不 `setState`。
/// `size` 是普通广播流、**不重放当前值**：当本 widget 挂载晚于 size 事件
/// （复用 Player、切清晰度、从小窗恢复、页面延后挂载等时序），事件被永久
/// 丢失，`_visible` 一直为 false，build 返回空 `SizedBox`。
/// 没有 `Texture` → 原生端不会触发 `VideoOutput.Resize` →
/// `controller.rect` 一直为 null → 死锁式黑屏。
/// 切小窗会新建 `SimpleVideo` State、重新 `initState` 才读到有效尺寸，
/// 于是表现为「有时候黑屏，切到小窗才显示画面」。
///
/// ── 本版修复 ────────────────────────────────────────────────
/// 1. `_visible` 初值同时看 `state.width/height` 与 `state.videoParams`
/// 2. 订阅 `stream.size` + `stream.videoParams`，任一变化都 `setState`
/// 3. 首帧后 post-frame 复判 + 最多 4 次 350ms 保底重试，覆盖「事件早于挂载」
/// 4. **关键**：有 textureId 且确认有视频输出时，即使 `rect` 还没到也渲染
///    `Texture`（父级约束 / 16:9 兜底尺寸），让原生端能触发 Resize 回填
///    rect，打破「没有 Texture 就没有 rect」的死锁
/// 5. 保留 1×1 rect 时盖 fill 色的原行为，避免花屏
class SimpleVideo extends StatefulWidget {
  const SimpleVideo({
    super.key,
    this.fill = Colors.black,
    required this.controller,
    this.aspectRatio,
    this.filterQuality = FilterQuality.low,
    this.mask,
  });

  final Color fill;
  final VideoController controller;
  final double? aspectRatio;
  final FilterQuality filterQuality;

  /// 为 true 时盖住旧帧（换片期间）。
  /// **仍会渲染 Texture**，只是叠一层不透明底色 —— 卸载 Texture 会切断
  /// 原生端的 VideoOutput.Resize 链，反而回到首帧黑屏死锁。
  final ValueListenable<bool>? mask;

  @override
  State<SimpleVideo> createState() => SimpleVideoState();
}

class SimpleVideoState extends State<SimpleVideo> {
  late double _devicePixelRatio = 1.0;

  /// 当前是否已有可显示的视频输出。
  late bool _visible = _hasVideoOutput();

  StreamSubscription<(int, int)>? _sizeSub;
  StreamSubscription? _paramsSub;
  Timer? _kickTimer;
  int _kickCount = 0;

  /// 从 Player 的当前状态判断是否已有视频尺寸。
  /// 用 `num` 接收，避免 fork 各版本 w/dw 的 int?/double? 差异导致类型错误。
  bool _hasVideoOutput() {
    final state = widget.controller.player.state;
    final params = state.videoParams;
    final num w = params.dw ?? params.w ?? state.width ?? 0;
    final num h = params.dh ?? params.h ?? state.height ?? 0;
    return w > 0 && h > 0;
  }

  bool get _hasUsableRect {
    final rect = widget.controller.rect.value;
    return rect != null && (rect.width > 1.0 || rect.height > 1.0);
  }

  void _refreshVisible() {
    if (!mounted) return;
    final next = _hasVideoOutput();
    // 变化了要重建；即使没变化，只要 rect 还没到也重建一次，
    // 让兜底 Texture 有机会挂上去触发 Resize。
    if (next != _visible || !_hasUsableRect) {
      _visible = next;
      setState(() {});
    }
  }

  /// size / videoParams 事件可能早于本 widget 挂载而丢失，
  /// 所以首帧后复判几次；次数有限，不会常驻轮询。
  void _scheduleKick() {
    _kickTimer?.cancel();
    if (_kickCount >= 4 || (_visible && _hasUsableRect)) return;
    _kickTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      _kickCount += 1;
      _refreshVisible();
      _scheduleKick();
    });
  }

  @override
  void initState() {
    super.initState();
    final player = widget.controller.player;

    _sizeSub = player.stream.size.listen((value) {
      final visible = value.$1 > 0 && value.$2 > 0;
      if (visible != _visible) {
        _visible = visible;
        if (mounted) setState(() {});
      }
    });
    _paramsSub = player.stream.videoParams.listen((_) => _refreshVisible());

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _refreshVisible();
      _scheduleKick();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
  }

  @override
  void didUpdateWidget(covariant SimpleVideo oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller ||
        oldWidget.aspectRatio != widget.aspectRatio) {
      _refreshVisible();
    }
  }

  @override
  void dispose() {
    _kickTimer?.cancel();
    _sizeSub?.cancel();
    _paramsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctr = widget.controller;
    return LayoutBuilder(
      builder: (context, constraints) {
        return ListenableBuilder(
          listenable: Listenable.merge(<Listenable?>[
            ctr.id,
            ctr.rect,
            widget.mask,
          ]),
          builder: (context, _) {
            final id = ctr.id.value;
            final rect = ctr.rect.value;
            final masked = widget.mask?.value ?? false;
            final hasUsableRect =
                rect != null && (rect.width > 1.0 || rect.height > 1.0);

            // 没有任何视频输出、也还没拿到纹理时保持空盒子。
            // 注意：只要 id 有效且 _visible 为真，即便 rect 为 null 也要继续
            // 往下走渲染兜底 Texture —— 这正是打破死锁的地方。
            if (id == null || (!_visible && !hasUsableRect)) {
              return const SizedBox();
            }

            final double width;
            final double height;
            if (hasUsableRect) {
              // 与原版完全一致的几何计算
              width = widget.aspectRatio == null
                  ? rect!.width / _devicePixelRatio
                  : rect!.height / _devicePixelRatio * widget.aspectRatio!;
              height = rect!.height / _devicePixelRatio;
            } else {
              // rect 尚未到达：给 Texture 一个有效尺寸，挂载后原生端会
              // 通过 VideoOutput.Resize 回填 rect，随后走上面的正常分支。
              final double boxWidth =
                  constraints.hasBoundedWidth && constraints.maxWidth > 0
                      ? constraints.maxWidth
                      : 640.0;
              final double ratio = widget.aspectRatio ?? 16.0 / 9.0;
              width = boxWidth;
              height = boxWidth / ratio;
            }

            return SizedBox(
              width: width,
              height: height,
              child: Stack(
                children: [
                  Texture(
                    textureId: id,
                    filterQuality: widget.filterQuality,
                  ),
                  // 1×1 rect（尚无有效画面）或换片遮挡：盖不透明底色。
                  // 换片时不卸载 Texture，只挡住上一个视频的残留帧。
                  if (masked ||
                      (rect != null &&
                          rect.width <= 1.0 &&
                          rect.height <= 1.0))
                    Positioned.fill(child: ColoredBox(color: widget.fill)),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
