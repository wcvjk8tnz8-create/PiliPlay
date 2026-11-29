import 'package:PiliPlus/pages/shorts/controller.dart';
import 'package:PiliPlus/pages/shorts/item.dart';
import 'package:PiliPlus/utils/shorts_gate.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Shorts 模式：全屏竖向翻页，只刷竖屏视频。
///
/// 「不会刷到横屏」由三层保证（详见 lib/utils/shorts_gate.dart）：
///   ① 入口只有明确竖屏才自动切进来
///   ② 列表里每一条都经过服务端 dimension 确认
///   ③ 播放器给出真实宽高后再判一次，横屏立刻踢出并自动滑下一条
class ShortsPage extends StatefulWidget {
  const ShortsPage({
    super.key,
    this.initialBvid,
    this.initialAid,
    this.initialTitle,
    this.initialCover,
  });

  final String? initialBvid;
  final int? initialAid;
  final String? initialTitle;
  final String? initialCover;

  @override
  State<ShortsPage> createState() => _ShortsPageState();
}

class _ShortsPageState extends State<ShortsPage> {
  late final ShortsController _c;
  final PageController _page = PageController();
  late bool _autoEnabled;

  @override
  void initState() {
    super.initState();
    _autoEnabled = ShortsGate.autoEnabled;
    _c = Get.put(ShortsController(), tag: 'shorts');
    _c.setInitial(
      bvid: widget.initialBvid,
      aid: widget.initialAid,
      title: widget.initialTitle,
      cover: widget.initialCover,
    );
    _c.init();
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _onReject(String bvid, {String? reason}) {
    if (!mounted) return;
    final maxIdx = _c.items.isEmpty ? 0 : _c.items.length - 1;
    final idx = _c.activeIndex.value.clamp(0, maxIdx).toInt();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_page.hasClients) _page.jumpToPage(idx);
    });
    SmartDialog.showToast('已拦下横屏：${reason ?? '尺寸不符'}');
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Obx(() {
            final items = _c.items;
            if (items.isEmpty) {
              return Center(
                child: _c.loading.value
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          const Icon(Icons.smart_display_outlined,
                              size: 48, color: Colors.white54),
                          const SizedBox(height: 12),
                          Text(
                            _c.message.value ?? '正在筛出竖屏视频…',
                            style: const TextStyle(color: Colors.white70),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton(
                            onPressed: _c.refresh,
                            child: const Text('换一批'),
                          ),
                        ],
                      ),
              );
            }
            return PageView.builder(
              controller: _page,
              scrollDirection: Axis.vertical,
              itemCount: items.length,
              onPageChanged: _c.onPageChanged,
              itemBuilder: (context, i) => ShortsItem(
                key: ValueKey(items[i].bvid),
                video: items[i],
                isActive: _c.activeIndex.value == i,
                onReject: _onReject,
                controller: _c,
              ),
            );
          }),
          // 顶部：标识 + 设置
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(Icons.smart_display_outlined,
                              size: 15, color: Colors.white),
                          SizedBox(width: 5),
                          Text('Shorts · 仅竖屏',
                              style: TextStyle(
                                  color: Colors.white, fontSize: 12)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: '设置',
                      icon: const Icon(Icons.tune_outlined,
                          color: Colors.white, size: 20),
                      onPressed: _showSettings,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSettings() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text('Shorts 设置',
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
              SwitchListTile(
                value: _autoEnabled,
                title: const Text('竖屏视频自动进入 Shorts',
                    style: TextStyle(color: Colors.white)),
                subtitle: const Text(
                  '关闭后竖屏视频仍走普通详情页；设置即时生效',
                  style: TextStyle(color: Colors.white54, fontSize: 11),
                ),
                onChanged: (v) {
                  ShortsGate.setAutoEnabled(v);
                  setSheet(() => _autoEnabled = v);
                  setState(() => _autoEnabled = v);
                },
              ),
              ListTile(
                leading: const Icon(Icons.refresh_outlined,
                    color: Colors.white70),
                title: const Text('换一批（重新筛竖屏）',
                    style: TextStyle(color: Colors.white)),
                onTap: () {
                  Get.back();
                  _c.refresh();
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}
