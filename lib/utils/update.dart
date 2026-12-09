import 'dart:io' show Platform;

import 'package:collection/collection.dart';
import 'package:PiliPlus/common/constants.dart';
import 'package:PiliPlus/http/api.dart';
import 'package:PiliPlus/http/browser_ua.dart';
import 'package:PiliPlus/http/init.dart';
import 'package:PiliPlus/utils/accounts/account.dart';
import 'package:PiliPlus/utils/page_utils.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/storage_key.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:PiliPlus/version_info.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show debugPrint, kDebugMode;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';

/// 0.2.4-beta：
///  · 更新源由 `Starfallan/PiliNara` 改为 **PiliPlay 本仓库**，并按平台
///    只取 `ios-v*` / `android-v*` 的 Release（本仓库两端分开打 tag）。
///  · 版本判定改用 tag 里的三段版本号与 `VersionInfo.version` 比较，
///    不再拿 Release 的 created_at 跟编译时间比 —— 后者会因为
///    「先编译、后创建 Release」把自己刚装的版本误报成有新版本。
///  · iOS 弹窗新增 LiveContainer 一键安装 / 加入订阅源 / 复制 IPA 直链。
abstract final class Update {
  static Future<void> checkUpdate([bool isAuto = true]) async {
    if (kDebugMode) return;
    SmartDialog.dismiss();
    try {
      final Map? data = await _fetchLatest();
      if (data == null) {
        if (!isAuto) {
          SmartDialog.showToast(
              '检查更新失败：PiliPlay 仓库未返回本平台 Release，请检查网络');
        }
        return;
      }

      final String tag = (data['tag_name'] ?? '').toString();
      if (_compareVersion(tag, VersionInfo.version) <= 0) {
        if (!isAuto) SmartDialog.showToast('已是最新版本');
        return;
      }
      if (isAuto && Pref.skipVersion == data['tag_name']) return;

      Map<String, dynamic>? bestAsset;
      if (Platform.isAndroid) {
        bestAsset = await _findBestAsset(data);
      }
      SmartDialog.show(
        animationType: SmartAnimationType.centerFade_otherSlide,
        builder: (context) {
          final colorScheme = ColorScheme.of(context);
          Widget downloadBtn(String text, {String? ext, String? url}) =>
              TextButton(
                onPressed: () => onDownload(data, ext: ext, url: url),
                child: Text(text),
              );
          return AlertDialog(
            title: const Text('🎉 发现新版本 · PiliPlay'),
            content: SizedBox(
              height: 280,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(tag, style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 8),
                    Text('${data['body'] ?? '（本版暂无说明）'}'),
                    const SizedBox(height: 6),
                    if (Platform.isIOS)
                      Text(
                        '来源：${Constants.sourceCodeUrl} · 本平台 Release\n'
                        '「LiveContainer 安装」会把 IPA 直链交给 LiveContainer；'
                        '深链同时复制到剪贴板，容器没弹出时可直接粘贴使用。',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.outline,
                        ),
                      ),
                    TextButton(
                      onPressed: () => PageUtils.launchURL(
                        '${Constants.sourceCodeUrl}/releases/tag/$tag',
                      ),
                      child: Text(
                        '查看 PiliPlay 本版 Release 与资产',
                        style: TextStyle(color: colorScheme.primary),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              if (isAuto)
                TextButton(
                  onPressed: () {
                    SmartDialog.dismiss();
                    GStorage.setting.put(
                      SettingBoxKey.skipVersion,
                      data['tag_name'],
                    );
                  },
                  child: Text(
                    '不再提醒',
                    style: TextStyle(color: colorScheme.outline),
                  ),
                ),
              TextButton(
                onPressed: SmartDialog.dismiss,
                child: Text(
                  '取消',
                  style: TextStyle(color: colorScheme.outline),
                ),
              ),
              if (Platform.isWindows) ...[
                downloadBtn('zip', ext: 'zip'),
                downloadBtn('exe', ext: 'exe'),
              ] else if (Platform.isLinux) ...[
                downloadBtn('rpm', ext: 'rpm'),
                downloadBtn('deb', ext: 'deb'),
                downloadBtn('targz', ext: 'tar.gz'),
              ] else if (Platform.isAndroid) ...[
                if (bestAsset != null)
                  downloadBtn(
                    '下载 APK (${bestAsset['name']})',
                    url: bestAsset['browser_download_url'],
                  )
                else
                  downloadBtn('Github'),
              ] else if (Platform.isIOS) ...[
                TextButton(
                  onPressed: () => _installViaLiveContainer(data),
                  child: Text(
                    'LiveContainer 安装',
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => _addLiveContainerSource(data),
                  child: Text('加入 LC 源'),
                ),
                TextButton(
                  onPressed: () => _copyIpaLink(data),
                  child: Text('复制 IPA 链接'),
                ),
                downloadBtn('Github'),
              ] else
                downloadBtn('Github'),
            ],
          );
        },
      );
    } catch (e) {
      if (kDebugMode) debugPrint('failed to check update: $e');
    }
  }

  /// 从 PiliPlay 仓库取「本平台」最新一条 Release。
  static Future<Map?> _fetchLatest() async {
    final res = await Request().get(
      Api.latestApp,
      options: Options(
        headers: {'user-agent': BrowserUa.mob},
        extra: {'account': const NoAccount()},
      ),
    );
    final dynamic raw = res.data;
    if (raw is! List || raw.isEmpty) return null;

    final String prefix = Platform.isIOS
        ? Constants.iosReleasePrefix
        : Platform.isAndroid
            ? Constants.androidReleasePrefix
            : '';
    final bool includePreRelease = Pref.preReleaseUpdate;
    final dynamic found = raw.firstWhere(
      (e) =>
          e is Map &&
          (includePreRelease || e['prerelease'] != true) &&
          (prefix.isEmpty ||
              (e['tag_name'] ?? '').toString().startsWith(prefix)),
      orElse: () => null,
    );
    return found is Map ? found : null;
  }

  static List<int>? _versionNums(String s) {
    final m = RegExp(r'(\d+)\.(\d+)\.(\d+)').firstMatch(s);
    if (m == null) return null;
    return <int>[
      int.parse(m.group(1)!),
      int.parse(m.group(2)!),
      int.parse(m.group(3)!),
    ];
  }

  /// latest > current 返回正数；解析不出来一律返回 0（不弹窗）。
  static int _compareVersion(String latestTag, String current) {
    final a = _versionNums(latestTag);
    final b = _versionNums(current);
    if (a == null || b == null) return 0;
    for (var i = 0; i < 3; i++) {
      if (a[i] != b[i]) return a[i].compareTo(b[i]);
    }
    return 0;
  }

  static String _versionOf(String tag) =>
      tag.replaceFirst(RegExp(r'^(ios|android)-v'), '');

  static String? _assetUrl(Map data, {bool ipa = false, String? exactName}) {
    final dynamic assets = data['assets'];
    if (assets is! List) return null;
    for (final a in assets) {
      if (a is! Map) continue;
      final String name = (a['name'] ?? '').toString();
      if (exactName != null && name == exactName) {
        return a['browser_download_url']?.toString();
      }
      if (ipa && name.toLowerCase().endsWith('.ipa')) {
        return a['browser_download_url']?.toString();
      }
    }
    return null;
  }

  static String _fallbackAssetUrl(String tag, String name) =>
      '${Constants.sourceCodeUrl}/releases/download/$tag/$name';

  static String _ipaUrl(Map data) {
    final String tag = (data['tag_name'] ?? '').toString();
    return _assetUrl(data, ipa: true) ??
        _fallbackAssetUrl(tag, 'PiliPlay_ios_${_versionOf(tag)}.ipa');
  }

  static String _sourceUrl(Map data) {
    final String tag = (data['tag_name'] ?? '').toString();
    return _assetUrl(data, exactName: Constants.sourceFileName) ??
        _fallbackAssetUrl(tag, Constants.sourceFileName);
  }

  /// LiveContainer 3.3.0+ 官方深链：`livecontainer://install?url=<IPA 直链>`。
  ///
  /// 在 LiveContainer 的 guest 进程里，宿主可能 hook 掉 openURL，所以
  /// **先复制深链到剪贴板再尝试打开**：即使没弹出来，也能直接粘到
  /// Safari，或 LiveContainer「My Apps → + → 从 URL 安装」。
  static Future<void> _installViaLiveContainer(Map data) async {
    SmartDialog.dismiss();
    final String link = '${Constants.liveContainerInstall}${_ipaUrl(data)}';
    try {
      await Utils.copyText(link, needToast: false);
    } catch (_) {}
    SmartDialog.showToast(
      '已复制安装链接；若 LiveContainer 未弹出，粘贴到 Safari 或「+ → 从 URL 安装」',
    );
    await PageUtils.launchURL(link);
  }

  /// `livecontainer://source?url=<piliplay-source.json>`：添加订阅源，
  /// 以后新版本会直接出现在 LiveContainer「源」选项卡里。
  static Future<void> _addLiveContainerSource(Map data) async {
    SmartDialog.dismiss();
    final String link = '${Constants.liveContainerSource}${_sourceUrl(data)}';
    try {
      await Utils.copyText(link, needToast: false);
    } catch (_) {}
    SmartDialog.showToast('已复制源链接；若未跳转，粘贴到 Safari 或「源 → +」');
    await PageUtils.launchURL(link);
  }

  static Future<void> _copyIpaLink(Map data) async {
    SmartDialog.dismiss();
    await Utils.copyText(_ipaUrl(data), toastText: 'IPA 直链已复制');
  }

  /// 关于页入口：不依赖「发现新版本」弹窗，随时把最新 IPA 交给
  /// LiveContainer 安装。
  static Future<void> liveContainerInstallFromRepo() async {
    if (kDebugMode) return;
    try {
      final Map? data = await _fetchLatest();
      if (data == null) {
        SmartDialog.showToast('未取到 PiliPlay 的 iOS Release，请检查网络');
        return;
      }
      await _installViaLiveContainer(data);
    } catch (e) {
      if (kDebugMode) debugPrint('liveContainer install: $e');
      SmartDialog.showToast('获取安装链接失败：$e');
    }
  }

  // 下载适用于当前系统的安装包
  static Future<void> onDownload(Map data, {String? ext, String? url}) async {
    SmartDialog.dismiss();
    if (url != null) {
      PageUtils.launchURL(url);
      return;
    }
    try {
      void download(String plat) {
        if (data['assets'].isNotEmpty) {
          for (Map<String, dynamic> i in data['assets']) {
            final String name = i['name'];
            if (name.contains(plat) &&
                (ext == null || ext.isEmpty ? true : name.endsWith(ext))) {
              PageUtils.launchURL(i['browser_download_url']);
              return;
            }
          }
          throw UnsupportedError('platform not found: $plat');
        }
      }

      if (Platform.isAndroid) {
        final AndroidDeviceInfo androidInfo =
            await DeviceInfoPlugin().androidInfo;
        download(androidInfo.supportedAbis.first);
      } else {
        download(Platform.operatingSystem);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('download error: $e');
      PageUtils.launchURL('${Constants.sourceCodeUrl}/releases/latest');
    }
  }

  static Future<Map<String, dynamic>?> _findBestAsset(Map data) async {
    final List assets = data['assets'] ?? [];
    if (assets.isEmpty) return null;

    if (Platform.isAndroid) {
      final AndroidDeviceInfo androidInfo =
          await DeviceInfoPlugin().androidInfo;
      final List<String> abis = androidInfo.supportedAbis;
      for (final String abi in abis) {
        final asset = assets.firstWhereOrNull(
          (e) => e['name'].toString().toLowerCase().contains(abi.toLowerCase()),
        );
        if (asset != null) return asset;
      }
      return assets.firstWhereOrNull(
        (e) => e['name'].toString().toLowerCase().contains('universal'),
      );
    }
    return null;
  }
}
