/// PiliNara ⇄ PiliPlus ⇄ PiliPlay 设置数据兼容层。
///
/// 三个项目的 Hive box 名相同（setting / video / localCache），
/// 绝大多数键也同名，差异集中在：
///   - PiliPlus 用 `fontWeight` 表示应用字重；PiliNara 改用
///     `appFontWeightV2`（旧键仍被弹幕字重复用，不能删）
///   - PiliNara 新增了一批键（subtitleSecondary*、antiGoods*、
///     enableOnlineTotal、danmakuMassiveMode、videoNodeConvert 等）
///   - 弹幕屏蔽规则从单行正则字符串演进为列表
///   - 早期版本导出的是扁平设置，而非三段结构
///
/// 策略：**只做归一，不做结构重构**。导入时：
///   ① 补齐三段结构  ② 补键别名  ③ 类型不符的键丢弃（交给默认值）
///   ④ 缺失键由 DefaultSettings 在启动时补齐
/// 导出到 PiliPlus 时反向剔除专有键并补回旧键别名。
///
/// 本文件不触碰登录 / 二维码模块（按维护者要求）。
abstract final class SettingsCompat {
  static const settingBox = 'setting';
  static const videoBox = 'video';
  static const localCacheBox = 'localCache';

  /// PiliNara / PiliPlay 相对 PiliPlus 新增的键。
  /// 导出为 PiliPlus 兼容格式时剔除，避免对方 putAll 后产生无用数据。
  static const Set<String> _pilinaraOnlyKeys = {
    'antiGoodsDyn',
    'antiGoodsReply',
    'appFontWeightV2',
    'cdnNodeConvert',
    'danmakuMassiveMode',
    'danmakuStatic2Scroll',
    'defaultAudioQa',
    'enableCommAntifraud',
    'enableCreateDynAntifraud',
    'enableCustomDanmakuFont',
    'enableOnlineTotal',
    'enableSponsorBlock',
    'enableWordRe',
    'forceInAppLinks',
    'remarkMids',
    'showDynDispute',
    'subtitleSecondaryBgOpacity',
    'subtitleSecondaryFontScale',
    'subtitleSecondaryFontScaleFS',
    'subtitleSecondaryFontWeight',
    'subtitleSecondarySpacing',
    'subtitleSecondaryStrokeWidth',
    'videoNodeConvert',
    'cjkFontFamily',
    'latinFontFamily',
  };

  /// 键别名：旧键 → 新键。旧键一律保留（可能被别的功能复用）。
  static const Map<String, String> _aliases = {
    'fontWeight': 'appFontWeightV2',
  };

  /// 需要列表类型的键。传入非 List 时丢弃，避免导入后运行时类型崩溃。
  static const Set<String> _listKeys = {
    'blockSettings',
    'danmakuBlockType',
    'speedsList',
  };

  /// 需要 Map 类型的键。
  static const Set<String> _mapKeys = {
    'customAppFont',
    'customAppFontNames',
  };

  static Map<String, dynamic> _asMap(dynamic v) =>
      v is Map ? Map<String, dynamic>.from(v) : <String, dynamic>{};

  static String detect(Map<String, dynamic> raw) {
    final s = _asMap(raw[settingBox]);
    if (s.isEmpty) {
      return raw.containsKey(settingBox) ? 'piliplus' : 'flat';
    }
    final hasNara = _pilinaraOnlyKeys.any((k) => s.containsKey(k));
    final hasNewWeight = s.containsKey('appFontWeightV2');
    if (hasNara || hasNewWeight) return 'pilinara';
    if (s.containsKey('fontWeight') && !hasNewWeight) return 'piliplus';
    return 'flat';
  }

  /// 把任意来源的 JSON 归一成本仓库三段结构。
  /// 不会抛异常：脏数据一律跳过，交给默认值。
  static Map<String, dynamic> normalize(Map<String, dynamic> raw) {
    final source = detect(raw);

    // ① 扁平结构：整包就是 setting
    final Map<String, dynamic> s;
    final Map<String, dynamic> v;
    final Map<String, dynamic> lc;
    if (source == 'flat') {
      s = Map<String, dynamic>.from(raw);
      v = <String, dynamic>{};
      lc = <String, dynamic>{};
    } else {
      s = _asMap(raw[settingBox]);
      v = _asMap(raw[videoBox]);
      lc = _asMap(raw[localCacheBox]);
    }

    // ② 键别名（旧键保留）
    for (final e in _aliases.entries) {
      if (s.containsKey(e.key) && !s.containsKey(e.value)) {
        final val = s[e.key];
        if (val is int) s[e.value] = val;
      }
    }

    // ③ 类型校验：不符的键直接丢弃，用默认值更安全
    for (final k in _listKeys) {
      if (s.containsKey(k) && s[k] is! List) s.remove(k);
      if (v.containsKey(k) && v[k] is! List) v.remove(k);
    }
    for (final k in _mapKeys) {
      if (s.containsKey(k) && s[k] is! Map) s.remove(k);
    }

    // ④ 清除 explicit null（Hive 里 null 会让部分 getter 抛错）
    s.removeWhere((_, val) => val == null);
    v.removeWhere((_, val) => val == null);
    lc.removeWhere((_, val) => val == null);

    return {
      settingBox: s,
      videoBox: v,
      localCacheBox: lc,
      '_origin': source,
    };
  }

  /// 反向：导出成 PiliPlus 能直接吃的格式。
  /// 剔除 PiliNara 专有键，把 appFontWeightV2 写回 fontWeight。
  static Map<String, dynamic> toPiliPlus(Map<String, dynamic> raw) {
    final s = _asMap(raw[settingBox]);
    for (final k in _pilinaraOnlyKeys) {
      s.remove(k);
    }
    final w = s['appFontWeightV2'];
    if (w is int) s['fontWeight'] = w;
    return {
      settingBox: s,
      videoBox: _asMap(raw[videoBox]),
      localCacheBox: _asMap(raw[localCacheBox]),
      '_format': 'piliplus',
    };
  }

  /// 导入后的简短说明，给 toast 用。
  static String describe(String origin) => switch (origin) {
        'pilinara' => 'PiliNara / PiliPlay 格式',
        'piliplus' => 'PiliPlus 格式',
        _ => '扁平设置格式',
      };
}
