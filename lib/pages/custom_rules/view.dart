import 'dart:convert';

import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/utils/storage.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

/// 自定义规则源（Kazumi 规则 JSON 兼容）。
///
/// 和 Kazumi 官方一样：**不内置任何站点规则**，全部由用户自己从剪贴板 /
/// JSON 文件导入。支持单条 JSON、JSON 数组、kazumi:// 链接（可含 base64）。
/// 字段兼容 Kazumi：api / type / name / version / baseURL / searchURL /
/// searchList / searchName / searchResult / chapterRoads / chapterResult /
/// referer / userAgent / usePost / searchMode / chapterMode 等。
///
/// 本轮交付的是规则管理 + 格式校验 + 导入导出框架；规则执行（HTTP +
/// XPath/JSONPath 抓取）不在这一版，页面里如实标注。
class CustomRulesPage extends StatefulWidget {
  const CustomRulesPage({super.key});

  @override
  State<CustomRulesPage> createState() => _CustomRulesPageState();
}

class _CustomRulesPageState extends State<CustomRulesPage> {
  static const String _storageKey = 'customRules';
  static const List<String> _required = [
    'name', 'baseURL', 'searchURL', 'searchList', 'searchName', 'searchResult',
  ];

  final List<Map<String, dynamic>> _rules = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    final raw = GStorage.setting.get(_storageKey);
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) {
          _rules.addAll(
            decoded.whereType<Map>().map((e) => Map<String, dynamic>.from(e)),
          );
        }
      } catch (_) {}
    }
    if (mounted) setState(() {});
  }

  Future<void> _save() async {
    await GStorage.setting.put(_storageKey, jsonEncode(_rules));
  }

  String _validate(Map<String, dynamic> r) {
    final missing = <String>[
      for (final k in _required)
        if ((r[k] ?? '').toString().trim().isEmpty) k,
    ];
    if (missing.isEmpty) {
      return '✓ 格式完整 · api ${r['api'] ?? '1'} · ${r['searchMode'] ?? 'xpath'}';
    }
    return '缺字段：${missing.join('、')}';
  }

  Future<void> _importFromClipboard() async {
    try {
      final data = await Clipboard.getData('text/plain');
      final text = data?.text?.trim();
      if (text == null || text.isEmpty) {
        SmartDialog.showToast('剪贴板是空的');
        return;
      }
      _import(text);
    } catch (e) {
      SmartDialog.showToast('读取剪贴板失败：$e');
    }
  }

  void _import(String rawText) {
    var text = rawText.trim();
    if (text.startsWith('kazumi://')) {
      text = text.substring('kazumi://'.length).trim();
      try {
        text = utf8.decode(base64.decode(text));
      } catch (_) {}
    }
    final dynamic decoded = jsonDecode(text);
    final List<dynamic> items = decoded is List ? decoded : <dynamic>[decoded];
    var added = 0;
    for (final item in items) {
      if (item is! Map) continue;
      final rule = Map<String, dynamic>.from(item);
      final name = (rule['name'] ?? '').toString().trim();
      if (name.isEmpty) continue;
      _rules.removeWhere((r) => r['name'] == name);
      _rules.add(rule);
      added++;
    }
    _save();
    setState(() {});
    SmartDialog.showToast(added > 0 ? '已导入 $added 条规则' : '没有识别到有效规则');
  }

  void _export() {
    Utils.copyText(const JsonEncoder.withIndent('  ').convert(_rules));
    SmartDialog.showToast('规则 JSON 已复制到剪贴板');
  }

  Future<void> _clear() async {
    _rules.clear();
    await _save();
    setState(() {});
    SmartDialog.showToast('已清空');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SimpleScaffold(
      appBar: AppBar(title: const Text('自定义规则源')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              'Kazumi 规则 JSON 兼容 · 不预置任何站点，规则全部由你自己导入。\n'
              '支持单条 JSON、JSON 数组、kazumi:// 链接（可含 base64）。\n'
              '本版提供管理 / 校验 / 导入导出；HTTP + XPath 规则执行引擎未内置。',
              style: TextStyle(
                fontSize: 12,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.content_paste_outlined),
            title: const Text('从剪贴板导入'),
            onTap: _importFromClipboard,
          ),
          ListTile(
            leading: const Icon(Icons.file_download_outlined),
            title: const Text('导出全部规则（复制 JSON）'),
            onTap: _export,
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined),
            title: const Text('清空全部规则'),
            onTap: _clear,
          ),
          const Divider(height: 1),
          if (_rules.isEmpty)
            Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Text(
                  '还没有规则',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            )
          else
            for (var i = 0; i < _rules.length; i++)
              _ruleTile(_rules[i], i, theme),
        ],
      ),
    );
  }

  Widget _ruleTile(Map<String, dynamic> rule, int index, ThemeData theme) {
    final name = (rule['name'] ?? '未命名').toString();
    final base = (rule['baseURL'] ?? '').toString();
    final version = (rule['version'] ?? '').toString();
    return ListTile(
      leading: const Icon(Icons.extension_outlined),
      title: Text(name),
      subtitle: Text(
        '${version.isEmpty ? '' : 'v$version · '}$base\n${_validate(rule)}',
        style: TextStyle(
          fontSize: 12,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      isThreeLine: true,
      trailing: IconButton(
        icon: const Icon(Icons.close, size: 18),
        onPressed: () async {
          _rules.removeAt(index);
          await _save();
          setState(() {});
        },
      ),
    );
  }
}
