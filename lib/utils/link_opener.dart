import 'dart:async';

import 'package:PiliPlus/utils/storage_pref.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// 统一的外部链接打开器。
///
/// 为什么需要它：在 LiveContainer / SideStore 的「容器」环境里，guest app
/// 并不是系统眼里的独立 App —— 系统只认宿主 (LiveContainer) 的 Info.plist，
/// guest 自己声明的 LSApplicationQueriesSchemes / CFBundleURLTypes 全部不作数，
/// 且 UIApplication.shared 属于宿主进程。LiveContainer 还会 hook guest 的
/// openURL 系列调用（TweakLoader/UIKit+GuestHooks.m），把它转成
/// livecontainer://open-web-page 并弹确认框。结果就是 url_launcher 的
/// launchUrl(...) 返回 false 或静默无反应 —— 看起来「跳不了浏览器」。
///
/// 对策：不依赖单一通道，逐级降级，最后一级完全不跨进程（应用内网页），
/// 因此在任何容器里都能用。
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
      return await launchUrl(uri, mode: mode).timeout(
        _timeout,
        onTimeout: () => false,
      );
    } catch (_) {
      return false;
    }
  }

  /// 应用内网页：完全在本进程内渲染，不需要系统跳任何 App。
  static bool _openInApp(String url) {
    try {
      Get.toNamed(
        '/webview',
        parameters: {'url': url},
        arguments: const {'inApp': true},
      );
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

    // 兼容模式：容器用户可在「关于」页一键开启，跳过所有跨进程尝试
    if (Pref.forceInAppLinks) {
      if (_openInApp(link)) return;
    } else {
      // ① 正常系统环境：优先交给外部浏览器
      if (await _tryLaunch(uri, mode)) return;

      // ② 容器内 externalApplication 常被宿主拦截，逐个降级
      for (final m in const [
        LaunchMode.externalNonBrowserApplication,
        LaunchMode.platformDefault,
        LaunchMode.inAppWebView,
      ]) {
        if (m == mode) continue;
        if (await _tryLaunch(uri, m)) return;
      }

      // ③ 应用内网页 —— 容器里 100% 可用
      if (_openInApp(link)) {
        SmartDialog.showToast('外部浏览器不可用，已改为应用内打开');
        return;
      }
    }

    // ④ 最后兜底：复制，用户可自行粘贴到 Safari
    try {
      Utils.copyText(link);
    } catch (_) {}
    SmartDialog.showToast('外部浏览器不可用，链接已复制，可粘贴到 Safari');
  }
}
