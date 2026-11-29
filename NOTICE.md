# NOTICE — 署名与许可说明

## 项目谱系

| 项目 | 地址 | 许可 |
|---|---|---|
| PiliPlus（上游） | https://github.com/bggRGjQaUbCoE/PiliPlus | GPL-3.0 |
| PiliNara（直接来源） | https://github.com/Starfallan/PiliNara | GPL-3.0 |
| **PiliPlay（本仓库）** | https://github.com/wcvjk8tnz8-create/PiliPlay | **GPL-3.0** |

本仓库由 `Starfallan/PiliNara` 的 `main` 分支 fork 而来（commit `eca9c04eb59e`），
先前曾以 SmoothBili 名义发布，现统一改名为 **PiliPlay**。
在此向两个项目的原作者及所有贡献者致谢。

## 本仓库的修改

1. 应用名 / iOS 显示名改为 `PiliPlay`；iOS `PRODUCT_BUNDLE_IDENTIFIER`
   改为 `com.piliplay.app`，以便与上游共存安装。
2. 替换全部 iOS AppIcon 尺寸、启动屏 6 张（浅/深 × 1x/2x/3x）及
   `assets/images/logo/logo*.png`，并提供透明底素材。
3. 新增 `lib/utils/default_settings.dart`：出厂推荐设置（仅补齐缺失键、
   不覆盖用户改动），在 `GStorage.init()` 里调用；关于页提供一键恢复。
   刻意排除 `buvid` / `blockUserID` / `quickFavId` 三项个人数据。
4. 新增中英文字体分离：`lib/utils/storage_key.dart` /
   `storage_pref.dart` / `lib/utils/theme_utils.dart` /
   `lib/pages/setting/pages/dual_font_page.dart`。拉丁字体作 `fontFamily`
   首选、中文字体作 `fontFamilyFallback`，依赖 Flutter 字形级回退。
5. 新增 `lib/pages/link_card/view.dart`（纯 Flutter 链接卡片页）与
   `lib/utils/link_opener.dart`；修改 `lib/utils/page_utils.dart`、
   `lib/pages/login/web_login_view.dart`、`lib/pages/about/view.dart`、
   `ios/Runner/Info.plist`，统一外部链接入口并兼容 LiveContainer。
6. 品牌化导出文件名（`piliplay_*`）、WebDAV 备份名、归档字体名、
   下载目录、日志前缀、VSCode 配置、各平台显示名与 CI 产物名。
7. 重写 `.github/workflows/ios.yml` 与 `scripts/` 下的辅助脚本，
   新增 `README.md` / `README.en.md` / 本文件。
8. `pubspec.yaml` 的 Dart 包名 `PiliPlus` 保留：1446 个 Dart 文件依赖
   `import 'package:PiliPlus/...'`，改名会导致整体编译失败（仅内部包名）。

## 保留的技术标识（重要）

以下 `com.example.pilinara` / `pilinara` 标识**有意保留**，属于内部技术标识，
用户不可见；改动会破坏功能，故不做品牌替换：

| 位置 | 原因 |
|---|---|
| `android/app/build.gradle.kts` / `AndroidManifest.xml` 的 package | 与 Kotlin/Java 源码包名一致 |
| `lib/utils/android/bindings.g.dart` / `tool/jnigen.dart` | jnigen 生成的 JNI 类路径 `com/example/pilinara/AndroidHelper` |
| `lib/services/audio_handler.dart` / `lib/utils/ios/pip_helper.dart` | MethodChannel 名需与原生端一致 |
| `linux/CMakeLists.txt` / `windows/CMakeLists.txt` 的 `BINARY_NAME` | 与打包脚本、桌面文件路径耦合 |
| `macos/Runner.xcodeproj` 的 `pilinara.app` | Xcode 产物路径 |
| `lib/pages/webview/view.dart` 的 linux context menu id | 与原生插件注册名一致 |
| `lib/http/api.dart` 的上游 releases URL | 用于检查 PiliNara 上游更新 |
| `CHANGELOG.md` 的历史条目 | 上游变更记录，不应改写 |

9. 新增 `lib/utils/compat/settings_compat.dart`，并修改
   `lib/utils/storage.dart` 与 `lib/pages/about/view.dart`，实现
   PiliNara / PiliPlus / 扁平三种设置格式的导入归一与双格式导出。
   **底层数据层（Hive / GetX）保持原样，未重建**；二维码与登录模块
   按要求完全不做改动。
10. 新增 `scripts/piliplay_download.py`：桌面端下载辅助，仅用用户自己的
   登录态调公开播放接口、按账号权限取流。明确不伪造会员身份、
   不绕过鉴权或计费、不解锁大会员专属画质。
11. 修改 `lib/pages/link_card/view.dart` / `lib/utils/link_opener.dart`，
   把 LiveContainer 宿主接管 openURL 导致「系统浏览器跳回应用内」的
   原理与三种可行做法写进 UI，并重排打开通道。
12. Android 工作流产物名统一为 `PiliPlay_android_*`（显示名同步）。

13. 新增 `lib/common/style/swiftui_style.dart` 与
    `lib/common/widgets/swiftui/sections.dart`，修改
    `lib/utils/theme_utils.dart`、`lib/utils/storage_pref.dart`、
    `lib/pages/about/view.dart`：在 **同一套 Flutter 代码库**内提供
    SwiftUI 观感的 ThemeData 适配与手动开关（默认 iOS 开 / Android 关）。
    **本轮不改动任何接口、WBI 签名、buvid / bili_ticket / dm_img、
    二维码、登录模块、凭据存储、Hive 结构与设置导入兼容层。**
14. 移除 `ios-swiftui/` 独立原生工程；`.github/workflows/ios.yml`
    恢复为 `flutter build ios` 出包流程。iOS 与 Android 均为 Flutter 前端。

15. 新增 `lib/plugin/pl_player/widgets/simple_video.dart`
    （media-kit fork `simple_video_texture.dart` 的本地修复版，同名同 API），
    并修改 `lib/plugin/pl_player/view/view.dart`、
    `lib/common/widgets/pip_mini_video_content.dart`、
    `lib/common/widgets/image_viewer/gallery_viewer.dart` 的 import：
    修复自 PiliNara 继承的视频首帧黑屏（`_visible` 只在 initState 读一次、
    size 广播事件丢失导致「没有 Texture 就没有 rect」的死锁）。
    **未改动接口、WBI、buvid、bili_ticket、dm_img、二维码、登录、数据层，
    也未改动 Android surface attach 时序。**

16. 修改 `lib/plugin/pl_player/controller.dart`（新增
    `frameMasked` 视图信号）、`lib/plugin/pl_player/widgets/simple_video.dart`
    （新增可选 `mask`）、`lib/plugin/pl_player/view/view.dart`、
    `lib/common/widgets/pip_mini_video_content.dart`：修复切换视频时
    短暂显示上一个视频的残留帧问题；换片期间仍挂载 Texture、只叠
    不透明底色，避免切回首帧黑屏死锁。
17. 修改 `lib/pages/video/view.dart`、
    `lib/pages/video/introduction/ugc/view.dart`、
    `lib/pages/video/introduction/pgc/view.dart`：播放器顶栏增加
    直达「下载视频」按钮、简介页增加显眼下载条，文案统一为「下载」
    （原为「缓存」）。下载服务与 `onDownload` 未改动。

18. 0.2.0 原生 SwiftUI 重构：恢复并扩展 `ios-swiftui/` 工程
    （新增 `Shared/Glass.swift`、`Shared/EmptyStateView.swift`、
    `Features/Dynamic/DynamicView.swift`、`Features/History/HistoryView.swift`、
    `Features/Download/DeviceDownloadView.swift`、
    `Services/SnapAnyService.swift`、`Services/DeviceFileStore.swift`；
    改写 `App/RootView.swift`、`Features/Profile/ProfileView.swift`、
    `Features/Settings/SettingsView.swift`、
    `Features/Video/VideoDetailView.swift`）。iOS 布局参考用户截图的
    侧边栏 / 顶部胶囊标签栏（Liquid Glass 观感、无彩色渐变背景）。
    **Core（接口 / WBI / buvid / bili_ticket / dm_img / 二维码 / 登录 /
    凭据）保持原样**；`.github/workflows/ios.yml` 恢复 XcodeGen 出包。
19. 新增 `scripts/snapany_download.py` 与
    `lib/pages/video/device_download_sheet.dart`：「下载」语义改为
    **直接到本机**（SnapAny 网页版 / 官方 REST API），应用内离线缓存
    保留并改名区分。不伪造登录态、不绕过会员鉴权与计费。
20. Android 保持 Flutter；版本 0.1.0 → 0.2.0（超大改动）。

21. 0.2.0 全量补齐（重做 Lite）：新增
    `ios-swiftui/PiliPlay/Extensions/{LooseAccess,ExtraModels,BiliService+Extra}.swift`、
    `Services/{SettingsStore,PresetStore,PiliPlayFont,DanmakuFilterEngine,
    RecommendFilterEngine,ExternalLinkOpener,SubtitleEngine,
    OfflineDownloadManager}.swift`、
    `Features/{Live/LiveView,PGC/PgcView,Download/OfflineCacheView,
    Settings/DanmakuFilterView,Settings/RecommendFilterView,
    Settings/TypographySettingsView,Settings/SubtitleSettingsView,
    Settings/LinkSettingsView,Settings/PresetView,More/AllFeaturesView}.swift`
    与 `Resources/Data/` 六份资源；改 `App/RootView.swift`、
    `Features/Profile/ProfileView.swift`、`Features/Home/HomeView.swift`、
    `Features/Video/VideoDetailView.swift`、`Features/Ranking/RankingView.swift`、
    `Features/Settings/SettingsView.swift` 仅用于接入新入口与过滤。
    **Core/、LoginView.swift、BiliPlayerView.swift、DanmakuLayer.swift
    一字未改**（二维码 / WBI / buvid / bili_ticket / dm_img / 凭据保持上游）。
    `lib/` 下 Flutter 文件本轮零改动，Android 产物原样有效。
    版本仍 0.2.0，覆盖同 tag 产物。

22. 0.2.1：iOS 交付**改回 Flutter**。0.2.0 的原生 SwiftUI 版因
    `Set-Cookie` 响应头未解析，登录一直取不到 Cookie，用户判定不可用，
    本版起 `ios-swiftui/` 整个目录移除，`.github/workflows/ios.yml`
    恢复 `flutter build ios` 出包。二维码 / WBI / buvid / bili_ticket /
    dm_img / 登录 / 凭据沿用 Flutter 上游，未改动。
23. 液态玻璃观感（**仍是 Flutter**）：新增
    `lib/common/style/liquid_glass.dart`
    （`LiquidGlassBackgroundPainter` / `LiquidDistortionPainter` /
    `LiquidGlassSurfacePainter` / `LiquidGlassSurface` / `LiquidGlassOrb` /
    `LiquidGlassCapsuleBar` / `LiquidGlassShell` / `LiquidGlassShowcase`）
    与 `lib/common/style/liquid_glass_style.dart`（ThemeData 适配）。
    改 `lib/utils/theme_utils.dart` 两行切到 `LiquidGlassStyle.apply`、
    `lib/main.dart` 两行挂 `LiquidGlassShell`、
    `lib/pages/about/view.dart`（开关文案 + 预览卡片）、
    `lib/common/widgets/swiftui/sections.dart`（分组容器改用玻璃）。
    对照用户提供的 CSS：彩色 radial-gradient 底、backdrop blur、
    saturate/brightness 近似、feTurbulence/feDisplacementMap 近似、
    内发光与 1px 高光边。**纯视图层**，不碰接口 / 登录 / 二维码 /
    播放器 / 弹幕 / Hive 数据层。
24. 版本 0.2.0 → 0.2.1（大改动）。

25. 0.2.1.1：修复 0.2.1 开屏白屏。`lib/common/style/liquid_glass.dart`
    的 `LiquidGlassShell` 由 `Stack + Positioned.fill`（三层不透明渐变
    盖住 Navigator、loose constraints 让内容塌陷）改为
    `CustomPaint(painter, child)`；painter 补防误用注释；新增
    `--dart-define=PILIPLAY_NO_GLASS` 应急逃生开关。
    `.github/workflows/ios.yml` 的 dispatch tag 改从 `VERSION` 读完整四段，
    避免小改动版本退化成三段 tag 覆盖旧 Release。
    仅视图层与构建脚本改动，接口 / 登录 / 二维码 / 数据层未动。

## 许可义务

- 本仓库整体以 **GPL-3.0** 发布，原 [`LICENSE`](LICENSE) 完整保留。
- 任何再分发（含 IPA / APK）需遵守 GPL-3.0：提供对应源代码、
  保留版权与许可声明、并明确标注修改。
- 第三方依赖许可（`assets/shaders/LICENSE`、
  `lib/utils/accounts/account_manager/LICENSE`、
  `assets/danmaku_merge/NOTICE.pakku`）原样保留。

## 声明

本项目仅供个人学习和测试使用，与哔哩哔哩官方无任何关联、未获授权或认可。
所用 API 均来自官方网站公开接口。**不提供任何破解内容，不解锁大会员画质或
付费内容，不提供任何绕过会员限制、鉴权或计费的工具与脚本**。
站内视频、封面、弹幕等版权归哔哩哔哩及原作者所有。
本项目永久免费、无广告、非盈利，赞助不解锁任何特权。


## 双前端改造（0.1.0）

13. 新增 `ios-swiftui/`：原生 SwiftUI iOS 前端，迁自本仓库维护者此前
    公开的 Swift 客户端（25 个 Swift 文件，其中 17 个 SwiftUI、
    3 个 UIKit 桥接用于 AVPlayer / 弹幕图层），按 PiliPlay 品牌与
    `#FB7299` 粉色主题改写。**iOS 交付不再由 Flutter 构建**。
14. `.github/workflows/ios.yml` 改为 xcodegen + xcodebuild 的 SwiftUI
    出包流程；`android.yml` 保持 Flutter 不变。Flutter 的 `ios/`
    Runner 代码保留但不产出 iOS Release。
15. 主题色统一 `#FB7299`：Flutter 调色板 / 默认值 / 出厂预设、
    SwiftUI `AccentColor.colorset` 与 `Theme.pink`、Android 启动色、
    Web 端 `--brand` / `--brand-2`。
16. `scripts/bump.py` 与 `VERSIONING.md` 增加 SwiftUI 工程版本同步。

SwiftUI 前端基于原 Swift 客户端，同样遵守 GPL-3.0 并保留其署名。
