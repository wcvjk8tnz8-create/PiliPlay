import 'dart:convert';

import 'package:PiliPlus/common/widgets/flutter/list_tile.dart';
import 'package:PiliPlus/common/widgets/scaffold/simple_scaffold.dart';
import 'package:PiliPlus/utils/rules/rule_model.dart';
import 'package:PiliPlus/utils/rules/rule_repo.dart';
import 'package:PiliPlus/utils/utils.dart';
import 'package:flutter/services.dart' show Clipboard;
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart' hide ListTile;

/// 自定义规则源（Kazumi 规则 JSON 兼容）+ 多源规则执行引擎入口。
///
/// 和 Kazumi 官方一样：**不内置任何站点规则**，全部由用户自己从剪贴板 /
/// JSON 导入。支持单条 JSON、JSON 数组、kazumi:// 链接（可含 base64）。
/// 引擎已内置：HTTP 请求 + 受限 XPath / JSONPath，搜索 → 选集 → 播放页。
class CustomRulesPage extends StatefulWidget {
  const CustomRulesPage({super.key});

  @override
  State<CustomRulesPage> createState() => _CustomRulesPageState();
}

class _CustomRulesPageState extends State<CustomRulesPage> {
  static const List<String> _required = <String>[
    'name',
    'baseURL',
    'searchURL',
    'searchList',
    'searchName',
    'searchResult',
  ];

  final List<AnimeRule> _rules = <AnimeRule>[];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    _rules
      ..clear()
      ..addAll(RuleRepo.all());
    if (mounted) setState(() {});
  }

  String _validate(AnimeRule r) {
    final m = r.toMap();
    final missing = <String>[
      for (final k in _required)
        if ((m[k] ?? '').toString().trim().isEmpty) k,
    ];
    if (r.requiresNewerClient) {
      return '需要更新客户端（规则 api ${r.api} > 支持 ${AnimeRule.apiLevel}）';
    }
    if (missing.isEmpty) {
      return '✓ 格式完整 · api ${r.api} · ${r.searchMode}';
    }
    return '缺字段：${missing.join('、')}';
  }

  Future<void> _save() =>
      RuleRepo.save(_rules.map((e) => e.toMap()).toList());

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
    final List<dynamic> items =
        decoded is List ? decoded : <dynamic>[decoded];
    var added = 0;
    for (final item in items) {
      if (item is! Map) continue;
      final rule = AnimeRule.fromMap(Map<String, dynamic>.from(item));
      if (rule.name.trim().isEmpty) continue;
      _rules.removeWhere((r) => r.name == rule.name);
      _rules.add(rule);
      added++;
    }
    _save();
    setState(() {});
    SmartDialog.showToast(
        added > 0 ? '已导入 $added 条规则，立即生效' : '没有识别到有效规则');
  }

  void _export() {
    Utils.copyText(const JsonEncoder.withIndent('  ')
        .convert(_rules.map((e) => e.toMap()).toList()));
    SmartDialog.showToast('规则 JSON 已复制到剪贴板');
  }

  Future<void> _clear() async {
    _rules.clear();
    await _save();
    setState(() {});
    SmartDialog.showToast('已清空，立即生效');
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
              '引擎已内置：HTTP + 受限 XPath / JSONPath，搜索、选集、取播放页。\n'
              '支持单条 JSON、JSON 数组、kazumi:// 链接（可含 base64）。',
              style: TextStyle(
                  fontSize: 12,
                  color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.search_outlined),
            title: const Text('搜索测试（跑规则）'),
            subtitle: const Text('并发执行全部已导入规则，看搜索 / 选集结果',
                style: TextStyle(fontSize: 12)),
            onTap: () => Get.toNamed('/ruleSearch'),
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
                child: Text('还没有规则',
                    style:
                        TextStyle(color: theme.colorScheme.onSurfaceVariant)),
              ),
            )
          else
            for (var i = 0; i < _rules.length; i++)
              _ruleTile(_rules[i], i, theme),
        ],
      ),
    );
  }

  Widget _ruleTile(AnimeRule rule, int index, ThemeData theme) {
    return ListTile(
      leading: const Icon(Icons.extension_outlined),
      title: Text(rule.name),
      subtitle: Text(
        '${rule.version.isEmpty ? '' : 'v${rule.version} · '}${rule.baseURL}\n'
        '${_validate(rule)}',
        style: TextStyle(
            fontSize: 12, color: theme.colorScheme.onSurfaceVariant),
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
