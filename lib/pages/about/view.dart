import 'dart:async';
import 'dart:io';

import 'package:PiliPlus/build_config.dart';
import 'package:PiliPlus/common/assets.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/common/style.dart';
import 'package:PiliPlus/common/style/liquid_glass.dart';
import 'package:PiliPlus/common/widgets/dialog/dialog.dart';
import 'package:PiliPlus/common/widgets/dialog/export_import.dart';
import 'package:PiliPlus/common/widgets/dialog/simple_dialog_option.dart';
import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/services/logger.dart';
import 'package:PiliPlus/utils/accounts.dart';
import 'package:PiliPlus/utils/android/bindings.g.dart';
import 'package:PiliPlus/utils/app_scheme.dart';
import 'package:PiliPlus/utils/cache_manager.dart';
import 'package:PiliPlus/utils/date_utils.dart';
import 'package:PiliPlus/utils/device_utils.dart';
import 'package:PiliPlus/utils/extension/num_ext.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/default_settings.dart';
import 'package:PiliPlus/pages/setting/pages/dual_font_page.dart';
import 'package:PiliPlus/utils/platform_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/update.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_design_icons_flutter/material_design_icons_flutter.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

class AboutPage extends StatefulWidget {
  const AboutPage({super.key, this.showAppBar = true});

  final bool showAppBar;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  final currentVersion =
      '${BuildConfig.versionName}+${BuildConfig.versionCode}';
  RxString cacheSize = ''.obs;

  late int _pressCount = 0;

  // 容器环境（LiveContainer 等）下外部浏览器不可用时的一键兼容开关
  late bool _forceInAppLinks =
      GStorage.setting.get(SettingBoxKey.forceInAppLinks,
          defaultValue: false) as bool;

  // SwiftUI 观感开关：默认跟随平台（iOS 开 / Android 关）
  late bool _swiftUIStyle = Pref.swiftUIStyle;

  @override
  void initState() {
    super.initState();
    getCacheSize();
  }

  @override
  void dispose() {
    cacheSize.close();
    super.dispose();
  }

  void getCacheSize() {
    CacheManager.loadApplicationCache().then((res) {
      if (mounted) {
        cacheSize.value = res.formatSize;
      }
    });
  }

  void _showDialog() => showDialog(
    context: context,
    builder: (context) => AlertDialog(
      constraints: Style.dialogFixedConstraints,
      content: TextField(
        autofocus: true,
        onSubmitted: (value) {
          Get.back();
          if (value.isNotEmpty) {
            PiliScheme.routePushFromUrl(value);
          }
        },
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const style = TextStyle(fontSize: 15);
    final outline = theme.colorScheme.outline;
    final subTitleStyle = TextStyle(fontSize: 13, color: outline);
    final showAppBar = widget.showAppBar;
    final padding = MediaQuery.viewPaddingOf(context);
    return SimpleScaffold(
      appBar: showAppBar ? AppBar(title: const Text('关于')) : null,
      body: ListView(
        padding: EdgeInsets.only(
          left: showAppBar ? padding.left : 0,
          right: showAppBar ? padding.right : 0,
          bottom: padding.bottom + 100,
        ),
        children: [
          GestureDetector(
            onTap: () {
              if (++_pressCount == 5) {
                _pressCount = 0;
                _showDialog();
              }
            },
            onSecondaryTap: PlatformUtils.isDesktop ? _showDialog : null,
            child: Image.asset(
              width: 150,
              height: 150,
              excludeFromSemantics: true,
              cacheWidth: 150.cacheSize(context),
              Assets.logo,
            ),
          ),
          ListTile(
            title: Text(
              Constants.appName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium!.copyWith(height: 2),
            ),
            subtitle: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '基于 PiliNara / PiliPlus 定制 · 无广告不追踪',
                  style: TextStyle(color: outline),
                  semanticsLabel: 'PiliPlay',
                ),
                const Icon(
                  Icons.accessibility_new,
                  semanticLabel: "无障碍适配",
                  size: 18,
                ),
              ],
            ),
          ),
          ListTile(
            onTap: () => Update.checkUpdate(false),
            onLongPress: () => Utils.copyText(currentVersion),
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => Utils.copyText(currentVersion),
            title: const Text('当前版本'),
            leading: const Icon(Icons.commit_outlined),
            trailing: Text(
              currentVersion,
              style: subTitleStyle,
            ),
          ),
          ListTile(
            title: Text(
              '''
Build Time: ${DateFormatUtils.format(BuildConfig.buildTime, format: DateFormatUtils.longFormatDs)}
Commit Hash: ${BuildConfig.commitHash}''',
              style: const TextStyle(fontSize: 14),
            ),
            leading: const Icon(Icons.info_outline),
            onTap: () => PageUtils.launchURL(
              '${Constants.sourceCodeUrl}/commit/${BuildConfig.commitHash}',
            ),
            onLongPress: () => Utils.copyText(BuildConfig.commitHash),
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : () => Utils.copyText(BuildConfig.commitHash),
          ),
          Divider(
            thickness: 1,
            height: 30,
            color: theme.colorScheme.outlineVariant,
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(Constants.sourceCodeUrl),
            leading: const Icon(Icons.code),
            title: const Text('项目源码'),
            subtitle: Text(Constants.sourceCodeUrl, style: subTitleStyle),
          ),
          ListTile(
            onTap: () => PageUtils.launchURL(Constants.upstreamCodeUrl),
            leading: const Icon(Icons.code),
            title: const Text('Fork 来源'),
            subtitle: Text(Constants.upstreamCodeUrl, style: subTitleStyle),
          ),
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
            subtitle: Text('AlipayHK · 不解锁任何特权', style: subTitleStyle),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
          ),
          if (Platform.isAndroid)
            ListTile(
              onTap: AndroidHelper.openLinkVerifySettings,
              leading: const Icon(MdiIcons.linkBoxOutline),
              title: const Text('打开受支持的链接'),
              trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
            ),
          ListTile(
            onTap: () {
              final v = !_forceInAppLinks;
              GStorage.setting.put(SettingBoxKey.forceInAppLinks, v);
              setState(() => _forceInAppLinks = v);
              SmartDialog.showToast(
                v ? '已开启：外部链接一律用应用内网页' : '已关闭兼容模式',
              );
            },
            leading: const Icon(Icons.language_outlined),
            title: const Text('外部链接兼容模式'),
            subtitle: Text(
              'LiveContainer / 容器环境点此切换 · 当前${_forceInAppLinks ? "开启" : "关闭"}\n'
              '开启后所有外链直接在应用内打开，不再跳浏览器',
              style: subTitleStyle,
            ),
            trailing: Icon(
              _forceInAppLinks
                  ? Icons.check_circle_outline
                  : Icons.radio_button_unchecked,
              size: 20,
              color: _forceInAppLinks ? theme.colorScheme.primary : outline,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: LiquidGlassShowcase(),
          ),
          ListTile(
            onTap: () {
              final v = !_swiftUIStyle;
              GStorage.setting.put('swiftUIStyle', v);
              setState(() => _swiftUIStyle = v);
              SmartDialog.showToast(
                v ? '已开启液态玻璃，重启应用后完全生效' : '已恢复默认 Flutter 观感',
              );
            },
            leading: const Icon(Icons.auto_awesome_outlined),
            title: const Text('液态玻璃界面'),
            subtitle: Text(
              '当前${_swiftUIStyle ? "开启" : "关闭"} · 默认 iOS 开、Android 关\n'
              '彩色渐变底 + 模糊增艳 + 液体折射 + 内发光，仍是 Flutter',
              style: subTitleStyle,
            ),
            trailing: Icon(
              _swiftUIStyle
                  ? Icons.check_circle_outline
                  : Icons.radio_button_unchecked,
              size: 20,
              color: _swiftUIStyle ? theme.colorScheme.primary : outline,
            ),
          ),
          ListTile(
            onTap: () => Get.to(() => const DualFontPage()),
            leading: const Icon(Icons.translate_outlined),
            title: const Text('中英文字体'),
            subtitle: Text('中文一套、英文/数字一套，分别全局指定', style: subTitleStyle),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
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
                SmartDialog.showToast('已恢复，重启应用后完全生效');
              },
            ),
            leading: const Icon(Icons.settings_backup_restore_outlined),
            title: const Text('恢复 PiliPlay 推荐设置'),
            subtitle: Text('一键回到维护者预设', style: subTitleStyle),
          ),
          ListTile(
            onTap: () =>
                PageUtils.launchURL('${Constants.sourceCodeUrl}/issues'),
            leading: const Icon(Icons.feedback_outlined),
            title: const Text('问题反馈'),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
          ),
          ListTile(
            onTap: () => Get.toNamed('/logs'),
            onLongPress: LoggerUtils.clearLogs,
            onSecondaryTap: PlatformUtils.isMobile
                ? null
                : LoggerUtils.clearLogs,
            leading: const Icon(Icons.bug_report_outlined),
            title: const Text('错误日志'),
            subtitle: Text('长按清除日志', style: subTitleStyle),
            trailing: Icon(Icons.arrow_forward, size: 16, color: outline),
          ),
          ListTile(
            onTap: () {
              if (cacheSize.value.isNotEmpty) {
                showConfirmDialog(
                  context: context,
                  title: const Text('提示'),
                  content: const Text('该操作将清除图片及网络请求缓存数据，确认清除？'),
                  onConfirm: () async {
                    SmartDialog.showLoading(msg: '正在清除...');
                    try {
                      await CacheManager.clearLibraryCache();
                      SmartDialog.showToast('清除成功');
                    } catch (err) {
                      SmartDialog.showToast(err.toString());
                    } finally {
                      SmartDialog.dismiss();
                    }
                    getCacheSize();
                  },
                );
              }
            },
            leading: const Icon(Icons.delete_outline),
            title: const Text('清除缓存'),
            subtitle: Obx(
              () => Text(
                '图片及网络缓存 ${cacheSize.value}',
                style: subTitleStyle,
              ),
            ),
          ),
          ListTile(
            title: const Text('导入/导出登录信息'),
            leading: const Icon(Icons.import_export_outlined),
            onTap: () => showImportExportDialog<Map<String, dynamic>>(
              context,
              title: '登录信息',
              localFileName: () => 'account',
              onExport: () =>
                  Utils.jsonEncoder.convert(Accounts.account.toMap()),
              onImport: Accounts.importJsonAccount,
            ),
          ),
          ListTile(
            title: const Text('导入/导出设置'),
            dense: false,
            leading: const Icon(Icons.import_export_outlined),
            onTap: () => showImportExportDialog<Map<String, dynamic>>(
              context,
              title: '设置',
              localFileName: () => 'setting_${DeviceUtils.platformName}',
              onExport: GStorage.exportAllSettings,
              onImport: GStorage.importAllJsonSettings,
            ),
          ),
          ListTile(
            title: const Text('导出设置（PiliPlus 兼容）'),
            dense: false,
            leading: const Icon(Icons.swap_horiz_outlined),
            subtitle: Text(
              '剔除 PiliNara 专有键，可直接导入原版 PiliPlus',
              style: subTitleStyle,
            ),
            onTap: () => showImportExportDialog<Map<String, dynamic>>(
              context,
              title: '设置 · PiliPlus 兼容',
              localFileName: () => 'setting_piliplus_${DeviceUtils.platformName}',
              onExport: GStorage.exportAllSettingsForPiliPlus,
              onImport: GStorage.importAllJsonSettings,
            ),
          ),
          ListTile(
            title: const Text('数据兼容说明'),
            leading: const Icon(Icons.hub_outlined),
            subtitle: Text(
              'PiliPlay ⇄ PiliNara ⇄ PiliPlus 设置互认 · 二维码模块保持原样',
              style: subTitleStyle,
            ),
            onTap: () => showConfirmDialog(
              context: context,
              title: const Text('数据兼容'),
              content: const Text(
                'Hive 数据层保持原样（未重建），在导入/导出边界做兼容：\n\n'
                '· 导入自动识别 PiliNara / PiliPlus / 早期扁平格式\n'
                '· 自动补键别名、剔除类型不符的脏数据\n'
                '· 缺失项由出厂推荐设置补齐\n'
                '· 导出可选「PiliPlus 兼容」格式\n'
                '· 登录信息与二维码模块不做改动\n\n'
                '不重建底层是刻意的：整个项目 1400+ 个 Dart 文件依赖现有 '
                'Hive / GetX 结构，推倒重写会导致全量编译失败。',
              ),
              onConfirm: () {},
            ),
          ),
          ListTile(
            title: const Text('导入/导出所有数据'),
            dense: false,
            leading: const Icon(Icons.archive_outlined),
            onTap: () => showDataImportExportDialog(context),
          ),
          ListTile(
            title: const Text('重置所有设置'),
            leading: const Icon(Icons.settings_backup_restore_outlined),
            onTap: () => showDialog(
              context: context,
              builder: (context) {
                return SimpleDialog(
                  clipBehavior: Clip.hardEdge,
                  title: const Text('是否重置所有设置？'),
                  children: [
                    DialogOption(
                      onPressed: () async {
                        Get.back();
                        await Future.wait([
                          GStorage.setting.clear(),
                          GStorage.video.clear(),
                        ]);
                        SmartDialog.showToast('重置成功');
                      },
                      child: const Text('重置可导出的设置', style: style),
                    ),
                    DialogOption(
                      onPressed: () async {
                        Get.back();
                        await GStorage.clear();
                        SmartDialog.showToast('重置成功');
                      },
                      child: const Text('重置所有数据（含登录信息）', style: style),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
