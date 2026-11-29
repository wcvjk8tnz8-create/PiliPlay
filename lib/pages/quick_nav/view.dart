import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/pages/custom_rules/view.dart';
import 'package:PiliPlus/pages/setting/pages/dual_font_page.dart';
import 'package:PiliPlus/utils/default_settings.dart';
import 'package:PiliPlus/utils/recommend_filter.dart';
import 'package:PiliPlus/utils/search_history_archive.dart';
import 'package:PiliPlus/utils/theme_utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

/// 顶栏「快捷导航」：0.2.0-beta 起从「关于」搬过来的 7 个高频入口。
///
/// 全部行为与原来的关于页一字不差，只是位置换了；关于页不再重复列。
void showQuickNav(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (_) => const QuickNavSheet(),
  );
}

class QuickNavSheet extends StatelessWidget {
  const QuickNavSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final outline = theme.colorScheme.outline;
    final subTitleStyle = TextStyle(fontSize: 13, color: outline);
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: outline.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text('快捷导航',
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: theme.colorScheme.onSurface)),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    onTap: () => showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('赞助开发者'),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset('assets/images/alipayhk.png'),
                              const SizedBox(height: 12),
                              const Text(
                                'PiliPlay 永久免费、无广告、非盈利。\n'
                                '赞助不解锁任何特权，仅用于覆盖开发成本。',
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Get.back(),
                            child: const Text('关闭'),
                          ),
                        ],
                      ),
                    ),
                    leading: const Icon(Icons.favorite_outline),
                    title: const Text('赞助开发者'),
                    subtitle: Text('AlipayHK · 不解锁任何特权',
                        style: subTitleStyle),
                    trailing: Icon(Icons.arrow_forward,
                        size: 16, color: outline),
                  ),
                  ListTile(
                    title: const Text('导入/导出搜寻记录'),
                    leading: const Icon(Icons.history_outlined),
                    subtitle: const Text('historyWord 单独导出，设置导出不含它',
                        style: TextStyle(fontSize: 12)),
                    onTap: () => showImportExportDialog<Map<String, dynamic>>(
                      context,
                      title: '搜寻记录',
                      localFileName: () => 'search_history',
                      onExport: SearchHistoryArchive.export,
                      onImport: SearchHistoryArchive.import,
                    ),
                  ),
                  ListTile(
                    title: const Text('Shorts 模式'),
                    leading: const Icon(Icons.smart_display_outlined),
                    subtitle: const Text('只刷竖屏 · 上下滑 · 横屏会被自动拦下',
                        style: TextStyle(fontSize: 12)),
                    onTap: () => Get.toNamed('/shorts'),
                  ),
                  ListTile(
                    title: const Text('投稿到 B 站'),
                    leading: const Icon(Icons.cloud_upload_outlined),
                    subtitle: const Text('上传本机影片到创作中心，分片上传带进度',
                        style: TextStyle(fontSize: 12)),
                    onTap: () => Get.toNamed('/upload'),
                  ),
                  ListTile(
                    title: const Text('自定义规则源'),
                    leading: const Icon(Icons.extension_outlined),
                    subtitle: const Text('内置 Kazumi 规则仓库同步 · 也可自己导入',
                        style: TextStyle(fontSize: 12)),
                    onTap: () => Get.to(() => const CustomRulesPage()),
                  ),
                  ListTile(
                    onTap: () => Get.to(() => const DualFontPage()),
                    leading: const Icon(Icons.translate_outlined),
                    title: const Text('中英文字体'),
                    subtitle: Text('中文一套、英文/数字一套，分别全局指定',
                        style: subTitleStyle),
                    trailing: Icon(Icons.arrow_forward,
                        size: 16, color: outline),
                  ),
                  ListTile(
                    onTap: () => showConfirmDialog(
                      context: context,
                      title: const Text('恢复推荐设置'),
                      content: Text(
                        '将 ${DefaultSettings.count} 项设置恢复为出厂推荐值。'
                        '你自定义的配置会被覆盖，登录信息不受影响。',
                      ),
                      onConfirm: () {
                        DefaultSettings.reset();
                        RecommendFilter.reload();
                        ThemeUtils.applyNow();
                        SmartDialog.showToast('已恢复并即时生效，无需重启');
                      },
                    ),
                    leading:
                        const Icon(Icons.settings_backup_restore_outlined),
                    title: const Text('恢复 PiliPlay 推荐设置'),
                    subtitle: Text('一键回到维护者预设', style: subTitleStyle),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
