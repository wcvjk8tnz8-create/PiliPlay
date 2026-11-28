import 'dart:convert';

import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/material.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

/// 纯 Flutter 链接卡片页。
///
/// 不依赖 WebView 插件、不依赖跨进程跳转 —— 在 LiveContainer / SideStore
/// 这类容器里也一定能显示。所有「打开」动作都由用户显式点击，
/// 失败也不会让页面消失，链接始终可复制。
class LinkCardPage extends StatelessWidget {
  const LinkCardPage({super.key, required this.url, this.reason});

  final String url;
  final String? reason;

  Future<void> _copy() async {
    try {
      Utils.copyText(url);
      SmartDialog.showToast('链接已复制');
    } catch (e) {
      SmartDialog.showToast('复制失败：$e');
    }
  }

  Future<void> _trySystem() async {
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    for (final mode in const [
      LaunchMode.externalApplication,
      LaunchMode.externalNonBrowserApplication,
      LaunchMode.platformDefault,
      LaunchMode.inAppWebView,
    ]) {
      try {
        if (await launchUrl(uri, mode: mode)
            .timeout(const Duration(seconds: 3), onTimeout: () => false)) {
          SmartDialog.showToast('已交给系统处理');
          return;
        }
      } catch (_) {}
    }
    SmartDialog.showToast('系统仍未接管，可复制后粘贴到 Safari');
  }

  /// LiveContainer 官方通道：宿主会收到 livecontainer://open-web-page 并弹确认框。
  Future<void> _tryLiveContainer() async {
    final encoded = Uri.encodeComponent(base64.encode(utf8.encode(url)));
    final uri = Uri.parse('livecontainer://open-web-page?url=$encoded');
    try {
      final ok = await launchUrl(uri, mode: LaunchMode.externalApplication)
          .timeout(const Duration(seconds: 3), onTimeout: () => false);
      SmartDialog.showToast(ok ? '已交给 LiveContainer' : '宿主未响应，可复制链接');
    } catch (e) {
      SmartDialog.showToast('宿主未响应：$e');
    }
  }

  void _tryInAppWebView() {
    try {
      Get.toNamed(
        '/webview',
        parameters: {'url': url},
        arguments: const {'inApp': true},
      );
    } catch (_) {
      SmartDialog.showToast('应用内网页不可用，可复制后粘贴到 Safari');
    }
  }

  Widget _btn(String label, IconData icon, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Card(
        margin: EdgeInsets.zero,
        child: ListTile(
          leading: Icon(icon, size: 22),
          title: Text(label),
          trailing: const Icon(Icons.chevron_right, size: 18),
          onTap: onPressed,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('打开链接')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          if (reason != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                reason!,
                style: TextStyle(color: theme.colorScheme.error, fontSize: 13),
              ),
            ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('链接地址',
                      style: TextStyle(
                          fontSize: 12,
                          color: theme.colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  SelectableText(url, style: const TextStyle(fontSize: 14)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '当前环境无法直接跳转外部浏览器时，可用下面任一方式。'
            '链接始终可复制，不会「点了没反应」。',
            style: TextStyle(
                fontSize: 13, color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          _btn('复制链接', Icons.copy_all_outlined, _copy),
          _btn('用系统浏览器打开', Icons.open_in_browser, _trySystem),
          _btn('交给 LiveContainer 打开', Icons.launch, _tryLiveContainer),
          _btn('用应用内网页打开', Icons.web, _tryInAppWebView),
          const SizedBox(height: 18),
          Text(
            '说明：在 LiveContainer 里，guest app 与宿主共用进程，'
            '系统只识别宿主的 Info.plist，url_launcher 常被宿主 hook 拦截。'
            '以独立 App 方式（AltStore / Sideloadly）安装时，第一条即可正常跳转 Safari。',
            style: TextStyle(
                fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
