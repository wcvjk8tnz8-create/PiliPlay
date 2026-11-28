import 'package:PiliPlus/utils/storage.dart';

/// 出厂推荐设置。
///
/// 来源：项目维护者导出的 PiliNara 设置文件（pad 版），作为所有新用户的默认值。
/// 只在「键不存在」时写入，绝不覆盖用户自己改过的设置。
///
/// 特意排除了三项个人数据，避免所有用户共用同一份导致串号 / 风控：
///   - buvid       设备指纹（应由客户端自行生成）
///   - blockUserID 个人黑名单 ID
///   - quickFavId  个人收藏夹 ID
abstract final class DefaultSettings {
  static const Map<String, dynamic> setting = {
  "CDNService": "hwb",
  "alwaysExapndIntroPanel": true,
  "antiGoodsDyn": true,
  "antiGoodsReply": true,
  "appFontWeightV2": 3,
  "appRcmd": true,
  "audioDelayMs": 0,
  "autoAudioOnlyInBackground": false,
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
  "continuePlayInBackground": true,
  "customAppFont": {},
  "customAppFontNames": {},
  "customColor": 18,
  "danmakuBlockType": [],
  "danmakuDuration": 12.0,
  "danmakuFixedV": false,
  "danmakuFontScale": 1.0,
  "danmakuFontScaleFS": 1.3,
  "danmakuFontSyncMode": 1,
  "danmakuLineHeight": 1.8,
  "danmakuMassiveMode": true,
  "danmakuOpacity": 0.8,
  "danmakuShowArea": 0.5,
  "danmakuStatic2Scroll": false,
  "danmakuStaticDuration": 4.0,
  "danmakuWeight": 5,
  "darkVideoPage": true,
  "defaultAudioQa": 30251,
  "defaultShowComment": false,
  "defaultVideoQa": 64,
  "dynamicDetailRatio": [
    53.08,
    46.92
  ],
  "enableAi": true,
  "enableAutoExit": true,
  "enableAutoLongPressSpeed": false,
  "enableCommAntifraud": true,
  "enableCreateDynAntifraud": true,
  "enableCustomDanmakuFont": false,
  "enableDanmakuMask": true,
  "enableGradientBg": true,
  "enableInAppPip": false,
  "enableOnlineTotal": true,
  "enableQuickDouble": false,
  "enableQuickFav": true,
  "enableSearchWord": true,
  "enableShowDanmaku": true,
  "enableShrinkVideoSize": false,
  "enableSponsorBlock": true,
  "enableSystemProxy": false,
  "enableWordRe": true,
  "exapndIntroPanelH": true,
  "floatingNavBar": true,
  "fontWeight": 7,
  "forceInAppLinks": true,
  "fullScreenMode": 1,
  "hardwareDecoding": "auto,auto-copy,auto-safe",
  "horizontalScreen": true,
  "isPureBlackTheme": false,
  "mainTabBarView": true,
  "maxCacheSize": 104857600,
  "memberTab": 1,
  "minDurationForRcmd": 0,
  "minPlayForRcmd": 1000,
  "openInBrowser": false,
  "playerVolume": 100.0,
  "preInitPlayer": true,
  "removeSafeArea": false,
  "schemeVariant": 9,
  "showDmChart": false,
  "showDynDispute": true,
  "showDynInteraction": true,
  "showFSActionItem": true,
  "showFsLockBtn": false,
  "showFsScreenshotBtn": false,
  "showVipDanmaku": true,
  "silentDownImg": true,
  "slideDismissReplyPage": true,
  "sliderOffset": 100,
  "strokeWidth": 1.0,
  "subtitleBgOpaticy": 0.67,
  "subtitleFontScale": 1.0,
  "subtitleFontScaleFS": 1.5,
  "subtitleFontWeight": 5,
  "subtitlePaddingB": 24,
  "subtitlePaddingH": 24,
  "subtitleSecondaryBgOpacity": 0.67,
  "subtitleSecondaryFontScale": 0.8,
  "subtitleSecondaryFontScaleFS": 1.1,
  "subtitleSecondaryFontWeight": 5,
  "subtitleSecondarySpacing": 4.0,
  "subtitleSecondaryStrokeWidth": 2.0,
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

  static const Map<String, dynamic> video = {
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

  static const Map<String, dynamic> localCache = {
  "historyPause": false
};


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

  /// 关于页「恢复 PiliPlay 推荐设置」：强制覆盖为出厂值。
  static void reset() {
    GStorage.setting.putAll(setting);
    GStorage.video.putAll(video);
    GStorage.localCache.putAll(localCache);
  }

  static int get count => setting.length + video.length + localCache.length;
}
