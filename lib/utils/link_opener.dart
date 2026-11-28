import 'dart:async';

import 'package:PiliPlus/pages/link_card/view.dart';
import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// 统一的外部链接入口。
///
/// 容器环境（LiveContainer）下 guest app 不是独立进程，系统只认宿主 Info.plist，
/// 且宿主会 hook 掉 guest 的 openURL。早期版本失败后跳 `/webview`，但该页依赖
/// 原生 WebView 插件，在 guest 里同样可能起不来 —— 表现仍是「点了没反应」。
///
/// 现在改为：失败后一律推 [LinkCardPage]（纯 Flutter、零插件），
/// 链接可见可复制，四种打开方式由用户点选，任何一条失败都不影响页面本身。
abstract final class LinkOpener {
  static const Duration _timeout = Duration(seconds: 3);

  static String normalize(String url) {
    final u = url.trim();
    if (u.startsWith('//')) return 'https:$u';
    if (!RegExp(r'^[a-zA-Z][a-zA-Z0-9+.-]*://').hasMatch(u)) {
      return 'https://$u';
    }
    return u;
  }

  static Future<bool> _tryLaunch(Uri uri, LaunchMode mode) async {
    try {
      return await launchUrl(uri, mode: mode)
          .timeout(_timeout, onTimeout: () => false);
    } catch (_) {
      return false;
    }
  }

  /// 兜底页：纯 Flutter，不跨进程、不用原生插件，容器里必定可见。
  static bool _showCard(String link, String reason) {
    try {
      Get.to(() => LinkCardPage(url: link, reason: reason));
      return true;
    } catch (_) {
      return false;
    }
  }

  static Future<void> open(
    String url, {
    LaunchMode mode = LaunchMode.externalApplication,
  }) async {
    final link = normalize(url);
    final uri = Uri.tryParse(link);
    if (uri == null) {
      SmartDialog.showToast('链接格式不正确：$url');
      return;
    }

    // 兼容模式（出厂默认开启）：不折腾系统跳转，直接给可见的链接卡片
    if (Pref.forceInAppLinks) {
      if (_showCard(link, '已开启兼容模式：容器里系统跳转会被宿主接管，请在此页选择方式')) {
        return;
      }
    } else {
      if (await _tryLaunch(uri, mode)) return;
      for (final m in const [
        LaunchMode.externalNonBrowserApplication,
        LaunchMode.platformDefault,
        LaunchMode.inAppWebView,
      ]) {
        if (m == mode) continue;
        if (await _tryLaunch(uri, m)) return;
      }
      if (_showCard(link, '系统浏览器未接管该链接，可用下面任一方式')) return;
    }

    // 连页面都推不起来（极端情况）：至少把链接复制走
    try {
      Utils.copyText(link);
    } catch (_) {}
    SmartDialog.showToast('链接已复制，可粘贴到 Safari');
  }
}
