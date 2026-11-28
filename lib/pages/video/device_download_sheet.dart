import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart';
import 'package:PiliPlus/utils/link_opener.dart';

/// 「下载到本机」= 通过 SnapAny 把视频变成设备里的文件，不是应用内离线缓存。
///
/// 纯 Flutter、零插件：链接一定看得见、能复制；打开 SnapAny 走统一外链
/// 兼容层（LiveContainer 等容器里也能用）。
const String kSnapAnyBiliURL = 'https://snapany.com/zh/bilibili';

void showDeviceDownloadSheet(BuildContext context, String bvid) {
  final link = 'https://www.bilibili.com/video/$bvid';
  showModalBottomSheet(
    context: context,
    useSafeArea: true,
    isScrollControlled: false,
    builder: (ctx) => Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '下载到本机',
            style: Theme.of(ctx).textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          const Text(
            '通过 SnapAny 解析，保存成设备里的 MP4 文件；'
            '应用内「离线缓存」是另一项功能。',
          ),
          const SizedBox(height: 12),
          Text(
            link,
            maxLines: 2,
            style: TextStyle(
              fontSize: 12,
              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: link));
              SmartDialog.showToast('链接已复制，粘贴到 SnapAny 即可');
            },
            icon: const Icon(Icons.copy, size: 18),
            label: const Text('复制 B 站链接'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => LinkOpener.open(kSnapAnyBiliURL),
            icon: const Icon(Icons.open_in_browser, size: 18),
            label: const Text('打开 SnapAny 网页版'),
          ),
          const SizedBox(height: 12),
          Text(
            '桌面端脚本：python3 scripts/snapany_download.py $bvid -o ~/Downloads',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '不伪造登录态、不绕过会员鉴权；清晰度以解析服务返回为准。',
            style: TextStyle(
              fontSize: 11,
              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    ),
  );
}
