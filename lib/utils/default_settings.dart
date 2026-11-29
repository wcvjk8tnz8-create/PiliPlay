import 'dart:convert';

import 'package:PiliPlus/utils/storage.dart';
import 'package:flutter/services.dart' show rootBundle;

/// 出厂推荐设置 —— **可自行修改**。
///
/// 真源是 `assets/settings/default_settings.json`，开发者/维护者直接改那份
/// JSON 即可调整所有新用户的默认值，不用碰 Dart。启动早期
/// `DefaultSettings.loadAsset()` 读取它；读不到时回退到下面这份同内容的常量。
///
/// 只在「键不存在」时写入，绝不覆盖用户自己改过的设置。
/// 特意排除设备/个人数据（buvid、blockUserID、本机字体路径等），
/// 避免所有用户共用导致串号 / 风控 / 路径失效。
abstract final class DefaultSettings {
  static const String assetPath = 'assets/settings/default_settings.json';
  static Map<String, dynamic>? _asset;

  static const Map<String, dynamic> _fallbackSetting =
      {
  "CDNService": "hwb",
  "alwaysExapndIntroPanel": true,
  "appRcmd": true,
  "audioDelayMs": 0,
  "autoAudioOnlyInBackground": false,
  "autoShortsMode": false,
  "alwaysBottomNav": true,
  "enableSwipeBack": true,
  "autoClearCache": true,
  "autoPiP": true,
  "autoPlayEnable": true,
  "autoUpdate": false,
  "blockSettings": [
    0,
    0,
    3,
    3,
    3,
    3,
    3,
    3,
    3,
    3,
    3
  ],
  "cachePlayInfo": true,
  "cdnSpeedTest": false,
  "continuePlayInBackground": true,
  "customColor": 4294921369,
  "danmakuBlockType": [],
  "danmakuDuration": 12.0,
  "danmakuFixedV": false,
  "danmakuFontScale": 1.0,
  "danmakuFontScaleFS": 1.3,
  "danmakuFontSyncMode": 1,
  "danmakuLineHeight": 1.8,
  "danmakuOpacity": 0.8,
  "danmakuShowArea": 0.5,
  "danmakuStaticDuration": 4.0,
  "danmakuWeight": 5,
  "darkVideoPage": true,
  "defaultShowComment": false,
  "defaultVideoQa": 64,
  "dmChartSource": 1,
  "dynamicDetailRatio": [
    53.08,
    46.92
  ],
  "enableAi": true,
  "enableAutoExit": true,
  "enableAutoLongPressSpeed": false,
  "enableDanmakuMask": true,
  "enableGradientBg": true,
  "enableInAppPip": false,
  "enableMYBar": true,
  "enableQuickDouble": false,
  "enableQuickFav": true,
  "enableSearchWord": true,
  "enableShowDanmaku": true,
  "enableShrinkVideoSize": false,
  "enableSystemProxy": false,
  "exapndIntroPanelH": true,
  "floatingNavBar": true,
  "fontWeight": 7,
  "fullScreenMode": 1,
  "hardwareDecoding": "auto,auto-copy,auto-safe",
  "horizontalScreen": true,
  "isPureBlackTheme": false,
  "mainTabBarView": true,
  "maxCacheSize": 104857600,
  "memberTab": 1,
  "minDurationForRcmd": 0,
  "minPlayForRcmd": 1000,
  "openInBrowser": true,
  "playerVolume": 100.0,
  "preInitPlayer": true,
  "rcmdSources": [
    "app",
    "desktop",
    "web"
  ],
  "removeSafeArea": false,
  "replyMinLevel": 0,
  "schemeVariant": 10,
  "showDmChart": false,
  "showDynInteraction": true,
  "showFSActionItem": true,
  "showFsLockBtn": false,
  "showFsScreenshotBtn": false,
  "showVipDanmaku": true,
  "silentDownImg": true,
  "slideDismissReplyPage": false,
  "sliderOffset": 100,
  "strokeWidth": 1.0,
  "subtitleBgOpaticy": 0.67,
  "subtitleFontScale": 1.0,
  "subtitleFontScaleFS": 1.5,
  "subtitleFontWeight": 5,
  "subtitlePaddingB": 24,
  "subtitlePaddingH": 24,
  "subtitleStrokeWidth": 2.0,
  "superResolutionType": 2,
  "textScale": 1.0,
  "themeMode": 2,
  "useRelativeSlide": true,
  "useSideBar": false,
  "videoBrightness": 0,
  "videoContrast": 0,
  "videoGamma": 0,
  "videoHue": 0,
  "videoSaturation": 0
};

  static const Map<String, dynamic> _fallbackVideo =
      {
  "cacheVideoFit": 1,
  "longPressSpeedDefault": 2.0,
  "playRepeat": 4,
  "playSpeedDefault": 1.0,
  "speedsList": [
    0.5,
    0.75,
    1.0,
    1.25,
    1.5,
    1.75,
    2.0,
    3.0,
    5.0,
    10.0,
    50.0,
    75.0,
    100.0
  ]
};

  static const Map<String, dynamic> _fallbackLocalCache =
      {};

  /// 在 GStorage.init() **之前** 调用（seed 在 init 内部执行）。
  static Future<void> loadAsset() async {
    try {
      final text = await rootBundle.loadString(assetPath);
      final decoded = jsonDecode(text);
      if (decoded is Map) _asset = Map<String, dynamic>.from(decoded);
    } catch (_) {}
  }

  static Map<String, dynamic> get setting {
    final v = _asset?['setting'];
    return v is Map ? Map<String, dynamic>.from(v) : _fallbackSetting;
  }

  static Map<String, dynamic> get video {
    final v = _asset?['video'];
    return v is Map ? Map<String, dynamic>.from(v) : _fallbackVideo;
  }

  static Map<String, dynamic> get localCache {
    final v = _asset?['localCache'];
    return v is Map ? Map<String, dynamic>.from(v) : _fallbackLocalCache;
  }

  static void _seedBox(dynamic box, Map<String, dynamic> data) {
    for (final e in data.entries) {
      if (!box.containsKey(e.key)) {
        box.put(e.key, e.value);
      }
    }
  }

  /// 首次启动时补齐默认值。已存在的键一律不动。
  static void seed() {
    _seedBox(GStorage.setting, setting);
    _seedBox(GStorage.video, video);
    _seedBox(GStorage.localCache, localCache);
  }

  /// 关于页「恢复推荐设置」：强制覆盖为出厂值。
  static void reset() {
    GStorage.setting.putAll(setting);
    GStorage.video.putAll(video);
    GStorage.localCache.putAll(localCache);
  }

  static int get count =>
      setting.length + video.length + localCache.length;
}
