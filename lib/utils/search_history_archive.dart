import 'dart:convert';

import 'package:PiliPlus/utils/storage.dart';

/// 搜寻记录（historyWord Hive box）的导入 / 导出。
///
/// 与「设置导入导出」分开：搜索历史是 `GStorage.historyWord`，
/// 不在 setting/video box 里，原来的导出并不会带上它。
abstract final class SearchHistoryArchive {
  static const String format = 'piliplay_search_history';

  static String export() {
    final raw = GStorage.historyWord.toMap();
    final data = <String, dynamic>{
      for (final e in raw.entries) e.key.toString(): e.value,
    };
    return const JsonEncoder.withIndent('  ').convert({
      'historyWord': data,
      '_format': format,
      '_count': data.length,
    });
  }

  static Future<void> import(Map<String, dynamic> json) async {
    final raw = json['historyWord'];
    if (raw is! Map) return;
    final box = GStorage.historyWord;
    await box.clear();
    await box.putAll(<dynamic, dynamic>{
      for (final e in raw.entries) e.key: e.value,
    });
  }
}
