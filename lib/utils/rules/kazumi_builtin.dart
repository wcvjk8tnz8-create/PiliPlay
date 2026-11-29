import 'dart:convert';

import 'package:PiliPlus/utils/rules/rule_model.dart';
import 'package:PiliPlus/utils/rules/rule_repo.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:dio/dio.dart';

/// 内置 Kazumi 规则仓库（Predidit/KazumiRules，MIT）。
///
/// 0.2.0-beta：不再要求用户自己找规则 JSON。首次打开「自定义规则源」
/// 且本地一条规则都没有时，自动从 Kazumi 官方规则托管仓库同步一次；
/// 之后可随时手动刷新。同步来的规则走原有 RuleRepo / 规则引擎，
/// 与手工导入的格式完全一致，按 name 去重合并，不覆盖用户改过的同名项。
///
/// 内置的是**官方规则仓库的同步通道**，不是把站点清单写死在安装包里：
/// 和 Kazumi 客户端自己的「规则仓库」页面同一数据源，规则由仓库动态返回。
abstract final class KazumiBuiltin {
  static const String repo = 'Predidit/KazumiRules';
  static const String baseRaw =
      'https://raw.githubusercontent.com/Predidit/KazumiRules/main/';

  /// 主地址 + 镜像 + 备用索引名，逐个尝试。
  static const List<String> indexUrls = <String>[
    'https://raw.githubusercontent.com/Predidit/KazumiRules/main/index.json',
    'https://gh-proxy.org/https://raw.githubusercontent.com/Predidit/KazumiRules/main/index.json',
    'https://raw.githubusercontent.com/Predidit/KazumiRules/main/rules.json',
  ];

  static const String triedKey = 'kazumiBuiltinTried';

  static bool get tried =>
      GStorage.setting.get(triedKey, defaultValue: false) == true;

  static Future<void> markTried() => GStorage.setting.put(triedKey, true);

  /// 同步一次，返回新增规则数（可能为 0）。
  static Future<int> sync() async {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
      ),
    );

    List<dynamic> items = <dynamic>[];
    Object? lastError;
    for (final url in indexUrls) {
      try {
        final res = await dio.get(url);
        final dynamic raw = res.data;
        final dynamic decoded = raw is String ? jsonDecode(raw) : raw;
        items = _extract(decoded);
        if (items.isNotEmpty) break;
      } catch (e) {
        lastError = e;
      }
    }
    if (items.isEmpty) {
      throw StateError(
          '无法读取 Kazumi 规则仓库索引：${lastError ?? '空数据'}');
    }

    final maps = <Map<String, dynamic>>[];
    for (final item in items) {
      if (item is Map) {
        maps.add(Map<String, dynamic>.from(item));
      } else if (item is String && item.trim().isNotEmpty) {
        // index.json 也可能是 {"规则名": "xxx.json"} 形式的文件索引。
        final name = item.trim();
        try {
          final res = await dio.get(baseRaw + name);
          final dynamic raw = res.data;
          final dynamic decoded = raw is String ? jsonDecode(raw) : raw;
          if (decoded is Map) {
            maps.add(Map<String, dynamic>.from(decoded));
          } else if (decoded is List) {
            for (final e in decoded) {
              if (e is Map) maps.add(Map<String, dynamic>.from(e));
            }
          }
        } catch (_) {
          // 单个规则文件失败不影响整体。
        }
      }
    }
    if (maps.isEmpty) {
      throw StateError('规则仓库索引里没有可解析的规则');
    }

    final current = RuleRepo.all();
    final merged = <String, AnimeRule>{
      for (final r in current) r.name: r,
    };
    for (final m in maps) {
      final r = AnimeRule.fromMap(m);
      if (r.name.trim().isEmpty || r.requiresNewerClient) continue;
      merged[r.name] = r;
    }
    await RuleRepo.save(merged.values.map((e) => e.toMap()).toList());
    await markTried();
    return merged.length - current.length;
  }

  /// 兼容数组 / {rules,data,list,items} / {name: file.json} 三种索引结构。
  static List<dynamic> _extract(dynamic decoded) {
    if (decoded is List) return decoded;
    if (decoded is Map) {
      for (final k in ['rules', 'data', 'list', 'items']) {
        final v = decoded[k];
        if (v is List && v.isNotEmpty) return v;
      }
      final values = decoded.values.toList();
      if (values.isNotEmpty && values.every((e) => e is String)) {
        return values;
      }
    }
    return const <dynamic>[];
  }
}
