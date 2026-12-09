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
| `lib/http/api.dart` 的 releases URL | 0.2.4-beta 起改为 PiliPlay 本仓库 |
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

0.1.0.1-beta：完全回退到 0.1.0 发布点（`31b5fee058`）后重做。
  移除 `lib/common/style/swiftui_style.dart`、
  `lib/common/widgets/swiftui/sections.dart`、`lib/pages/link_card/view.dart`
  与 about 页的两个开关；`lib/utils/link_opener.dart` 简化为直连系统浏览器。
  `theme_utils.dart` 去掉 SwiftUIStyle、iOS/macOS 改无手势转场、新增
  `applyNow()` 即时生效；`storage_pref.dart` 主题粉默认 4294921369、
  低栏默认开启；`default_settings.dart` 改为从
  `assets/settings/default_settings.json`（用户导出的 PiliPlus 设置，
  剔除设备/个人项）加载，`main.dart` 在 GStorage.init 前 loadAsset。
  新增 `lib/utils/rcmd_quality.dart`（推荐流质量层，接入 RcmdController）、
  `lib/utils/recommend_filter.dart` 的 reload()、
  `lib/utils/search_history_archive.dart`（搜寻记录导入导出）、
  `lib/pages/custom_rules/view.dart`（Kazumi 兼容自定义规则源，
  **不预置任何站点规则**）。`lib/http/` / WBI / buvid / bili_ticket /
  dm_img / 二维码 / 登录 / 凭据 / Hive / 播放器 / 弹幕数据层未改动。
  全部版本、tag、产物文件名改 beta 渠道。

0.1.1-beta：新增两组能力，底层（`lib/http/` B 站接口 / WBI /
  buvid / bili_ticket / dm_img / 二维码 / 登录 / 凭据 / Hive /
  播放器 / 弹幕）全部未改动。

  ① 客户端投稿到 B 站：`lib/http/creative_upload.dart`（独立 Dio，
  官方 Web 投稿流程 preupload → uploads → 分片 PUT → parts 合并 →
  add/v3，只用当前账号 Cookie 与 csrf）、
  `lib/pages/upload/view.dart`、`/upload` 路由、关于页入口。

  ② 多源规则执行引擎：新增 `lib/utils/rules/`（rule_model /
  xpath_mini / jsonpath_mini / rule_http / rule_engine / rule_repo），
  改写 `lib/pages/custom_rules/view.dart`，新增
  `lib/pages/custom_rules/search.dart` 与 `chapters.dart`、
  `/ruleSearch` 路由。Kazumi 规则 JSON 兼容，HTTP + 受限
  XPath / JSONPath 执行搜索与选集；**不预置任何站点规则**，
  全部由用户导入，与 Kazumi 官方一致。规则请求与 B 站请求完全隔离。

  版本 beta 渠道 0.1.0.1-beta → 0.1.1-beta。

0.1.2-beta：Shorts 模式。新增 `lib/models/shorts_video.dart`、
  `lib/utils/shorts_gate.dart`（竖屏白名单判定 + 自动开关）、
  `lib/pages/shorts/controller.dart`（逐条服务端 dimension 确认）、
  `lib/pages/shorts/view.dart`（竖向 PageView）、
  `lib/pages/shorts/item.dart`（media_kit 播放 + 运行时尺寸闸）。
  `lib/utils/page_utils.dart` 的 `toVideoPage` 增加明确竖屏自动切 Shorts
  与 `forceDetail` 逃生参数；`lib/models/common/nav_bar_config.dart` 末尾
  追加 `shorts` 导航项（低栏 / 侧边栏 / 抽屉同时出现），
  `lib/pages/main/controller.dart` 补齐老排序配置并处理新增 switch 分支；
  `lib/router/app_pages.dart` 增加 `/shorts`，关于页加入口。
  不预置任何站点内容，播放与详情请求仍走原有 B 站接口层。
  版本 0.1.1-beta → 0.1.2-beta。

0.1.2.1-beta：Shorts 补齐抖音式基础互动。新增
  `lib/pages/shorts/interaction.dart`（点赞 / 收藏 / 关注 / 计数，
  复用现有 VideoHttp / FavHttp 接口）、
  `lib/pages/shorts/comments.dart`（评论列表 + 发评论，
  复用 ReplyHttp / VideoHttp.replyAdd）；重写
  `lib/pages/shorts/item.dart`（单击暂停、双击点赞动画、循环、
  可拖进度条、长按 2x、静音、作者信息、分享面板、edl:// 音视频合并）；
  `lib/pages/shorts/controller.dart` 抽出共用设置面板，
  `view.dart` 改为复用。底层 lib/http/ 依旧零改动，
  三层竖屏白名单保持不变。版本 0.1.2-beta → 0.1.2.1-beta。

0.1.2.2-beta：自动进入 Shorts 预设改为关闭。
  `lib/utils/shorts_gate.dart` 的 `autoEnabled` 缺省由 `true` 改为 `false`；
  `assets/settings/default_settings.json` 与
  `lib/utils/default_settings.dart` 的 fallback 显式增加
  `"autoShortsMode": false`。`lib/pages/shorts/controller.dart` 的设置面板
  标出当前二选一状态，`lib/pages/shorts/view.dart` 在空态与加载态补
  「Shorts 设置」入口，`lib/utils/page_utils.dart` 同步注释。
  三层竖屏白名单、互动功能与导航配置均未改动。
  版本 0.1.2.1-beta → 0.1.2.2-beta。

0.1.2.3-beta：恢复 iOS / macOS 二级页面侧滑返回。
  查 git 历史确认 0.1.0 基线只配置了 Android builder，iOS/macOS 走
  `PageTransitionsTheme` 默认 Cupertino 转场（自带边缘手势）；
  0.1.0.1-beta 的显式 Zoom 覆盖才是问题根因。
  `lib/utils/theme_utils.dart` 改为**不覆盖** iOS/macOS，
  仅在新增开关关闭时才覆盖回 `ZoomPageTransitionsBuilder`；
  `lib/main.dart` 保持 `defaultTransition: Pref.pageTransition`
  （native 会走 ThemeData，改 Transition.cupertino 反而绕过默认）。
  新增 `Pref.enableSwipeBack`（预设 true，Hive key 用字符串字面量），
  出厂 JSON 与 Dart fallback 同步写入 `enableSwipeBack: true`；
  `lib/pages/setting/models/style_settings.dart` 加入调用
  `ThemeUtils.applyNow()` 的即时生效开关。未新增 SettingBoxKey 常量。
  `slideDismissReplyPage` 预设仍为 false，未改动。
  版本 0.1.2.2-beta → 0.1.2.3-beta。

0.1.2.4-beta：横屏 / 平板也使用底部悬浮胶囊栏。
  `lib/pages/main/controller.dart` 新增 `RxInt navLayoutTick`；
  `lib/pages/main/view.dart` 把方向判断抽成 `_syncNavLayout()`，
  并让 `build` 用 `Obx` 订阅 tick 即时重建主框架。
  新增 `Pref.alwaysBottomNav`（预设 true，Hive key 用字符串字面量），
  出厂 JSON 与 Dart fallback 同步写入 `alwaysBottomNav: true`；
  `lib/pages/setting/models/style_settings.dart` 加入
  「横屏也用底部导航栏」开关，改完立即生效不用重启。
  底栏仍是原有 `FloatingNavigationBar`，未更换控件；
  `useSideBar` / `autoSideBar` / `sideBarThreshold` 的上游逻辑保留，
  仅在本开关关闭时才生效。
  版本 0.1.2.3-beta → 0.1.2.4-beta。

0.1.2.5-beta：修复 Shorts 评论区加载不全 / 回复出不来。
  重写 `lib/pages/shorts/comments.dart`（唯一改动的代码文件）：
  根评论按登录 pn / 游客 next_offset 双通道分页，首屏连续补足、
  滚动自动续页、旧接口少量返回时降级到 `/main` 游标接口；
  合并 `topReplies`、按 `rpid` 去重、采用 `cursor.all_count`；
  主评论自带 `replies` 本地预览，点开后由
  `ReplyHttp.replyReplyList` 分页拉全部楼中楼并支持 @回复；
  新增热度 / 时间排序切换。`lib/http/` 与所有底层模块未改动，
  `ShortsComments` 构造参数不变，`lib/pages/shorts/item.dart` 未改。
  版本 0.1.2.4-beta → 0.1.2.5-beta。

0.1.2.6-beta：悬浮 / 满宽底栏都给内容腾出空间。
  `lib/common/widgets/main_layout.dart` 新增 `reserveForBottomNav` /
  `bottomNavGap` 与对应 `updateRenderObject`，performLayout 用实测
  `bottomNavSize.height` 收缩 body 高度（侧边栏路径不变）；
  `lib/pages/main/view.dart` 传入避让参数、把悬浮胶囊
  `bottomPadding` 由 8 改为 12、单 tab 时保留 `viewPadding.bottom`。
  `lib/pages/main/controller.dart` 的 `enableMYBar` / `floatingNavBar`
  由 final 缓存改为读 Pref 的 getter；
  `lib/pages/setting/models/style_settings.dart` 两者去掉
  `needReboot`、接 `_onNavLayoutChanged` 即时生效。
  底层 `lib/http/` 与所有核心模块未改动。
  版本 0.1.2.5-beta → 0.1.2.6-beta。

  构建修复：`SlottedMultiChildRenderObjectWidget.updateRenderObject`
  的参数是 `SlottedContainerRenderObjectMixin<MainType, RenderBox>`
  而非 `RenderObject`，改用 `covariant _RenderMainLayout` 以匹配父类签名。

0.1.2.7-beta：底栏模式补回常驻搜索键。
  `lib/pages/home/view.dart` 在标签栏那一行右侧新增
  `_compactSearchEntry()`（36px 放大镜，用 Obx 订阅
  `MainController.navLayoutTick`，仅 `useBottomNav` 时显示，
  侧边栏模式返回零宽避免重复），不额外增加布局高度、
  不受 `hideTopBar` 滚动收起影响；抽出 `_openSearch()`
  供大搜索框与小按钮共用 `hintText` 参数逻辑。
  `customAppBar()` 的显示条件保持原样，竖屏观感不变；
  `MainLayout` 与底栏避让逻辑未改，底层 `lib/http/` 及所有核心模块未动。
  版本 0.1.2.6-beta → 0.1.2.7-beta。

0.2.0-beta：顶栏快捷导航 + 内置 Kazumi + 搜索修卡。
  新增 `lib/pages/quick_nav/view.dart`：把关于页的 7 个高频入口
  （赞助 / 搜寻记录 / Shorts / 投稿 / 规则源 / 字体 / 恢复预设）
  搬进顶栏快捷导航 bottom sheet，行为不变；
  `lib/pages/about/view.dart` 删除这 7 项，只留一个跳转。
  `lib/pages/home/view.dart`：所有搜索入口统一为裸
  `Get.toNamed('/search')`（去掉 parameters 以修卡顿）；
  标签栏右侧扩展为搜索 / 通知 / 头像 / 快捷导航；
  `userAvatar` 默认点击改 `openMemberProfile()` 直接跳个人档案。
  新增 `lib/utils/rules/kazumi_builtin.dart`，同步
  `Predidit/KazumiRules`（MIT，Kazumi 官方规则托管仓库）：
  主地址 + gh 镜像 + 备用索引，兼容三种索引结构，按 name 去重
  合并进 `RuleRepo`，首次打开规则页本地为空时自动同步一次。
  `lib/pages/custom_rules/view.dart` 增加自动 / 手动同步与
  API 型规则校验放宽；`rule_model.dart` 的 `apiLevel` 由 1 提到 5。
  安装包不写死任何站点规则，清单由官方仓库动态返回；
  底层 `lib/http/`、二维码、登录、播放器、弹幕、Shorts 评论均未改动。
  版本 0.1.2.7-beta → 0.2.0-beta（超大改动）。

  构建修复：本仓库的 GetX 版本没有 `Get.bottomSheet`，
  快捷导航改用项目通用的 `showModalBottomSheet`（material_ui 导出），
  签名带 BuildContext，两个调用点改为 `() => showQuickNav(context)`。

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


## 版本规则与显示修复（0.2.1-beta）

新增 `lib/version_info.dart`（由 `scripts/bump.py` 从 `VERSION` 生成）
与 `scripts/check_version.py`；`lib/pages/about/view.dart` 的版本显示
由 `BuildConfig.versionName` 改为 `VersionInfo.version`。
`scripts/bump.py` 重写为三段规则（small 第三段 +1 / major 第二段 +1 /
huge 1.0.0），取消第四段；`VERSIONING.md` 同步。
`pubspec.yaml` 的 versionName 现在严格等于 `VERSION` 三段。
`.github/workflows/ios.yml` 与 `android.yml` 在 `build.ps1` 之前
插入 `python3 scripts/check_version.py` 一致性校验。
`lib/scripts/build.ps1` 未改动（它仍给 Android 的
`BuildConfig.versionName` 追加 commit hash，但该值已不用于显示）。
底层 `lib/http/`、二维码、登录、播放器、弹幕、快捷导航、
Kazumi 同步均未改动。版本 0.2.0-beta → 0.2.1-beta（小改）。


## 投稿上传修复（0.2.2-beta）

`lib/http/creative_upload.dart`：新增 `_uploadBases()`，兼容新版
preupload 的 `endpoint` / `endpoints` / `cdn` + `upos_uri` +
`put_query` 与老版 `url`，按官方 UPOS 协议拼
`https:{endpoint}/{path}?{put_query}`；init 支持多 CDN 线路重试；
分片 `chunk` 由 1 起改为 0 起；保留 put_query 不再丢 query；
各步校验 HTTP 状态与 `OK==1`，错误信息不再 dump 整个响应。
`lib/pages/upload/view.dart`：新增 `_source` 输入框（转载时显示并必填），
提交时把 `source` 传给 `add/v3`。
底层 `lib/http/` 其余接口、二维码、登录、播放器、弹幕、
快捷导航、Kazumi 同步均未改动。
版本 0.2.1-beta → 0.2.2-beta（按三段规则算小改）。


## Android 兼容性修复（0.2.3-beta）

`android/app/build.gradle.kts`：`targetSdk` 由 37（未来 API 预览）
降为 35，`compileSdk` 保持 37，`minSdk` 仍为 Flutter 默认值。
`.github/workflows/android.yml`：构建步骤改为先
`flutter build apk --release` 产出 universal 全 ABI 包并改名移走，
再 `--split-per-abi` 产出三个分包；Release / artifact 均把
universal 排第一位，notes 附设备对照表（S20 FE → universal 或
arm64-v8a；x86_64 仅模拟器）。
Dart 代码、底层接口、二维码、登录、播放器、弹幕、投稿上传均未改动。
版本 0.2.2-beta → 0.2.3-beta（三段规则的小改）。


## 更新源与 LiveContainer 安装（0.2.4-beta）

`lib/http/api.dart`：`Api.latestApp` 由
`api.github.com/repos/Starfallan/PiliNara/releases` 改为
`api.github.com/repos/wcvjk8tnz8-create/PiliPlay/releases`。
`lib/common/constants.dart`：新增 repoOwner / repoName / releasesApi /
iosReleasePrefix / androidReleasePrefix / sourceFileName /
liveContainerInstall / liveContainerSource 常量。
`lib/utils/update.dart`：按平台筛 `ios-v*` / `android-v*` Release；
版本判定改用 tag 三段号与 `VersionInfo.version` 比较；新增
`_installViaLiveContainer` / `_addLiveContainerSource` / `_copyIpaLink` /
`liveContainerInstallFromRepo`，使用 LiveContainer 3.3.0+ 官方深链
`livecontainer://install?url=` 与 `livecontainer://source?url=`，
深链先复制剪贴板再尝试打开以兼容 guest 宿主 hook。
`lib/pages/about/view.dart`：iOS 新增「LiveContainer 快捷安装」入口。
`.github/workflows/ios.yml`：Release notes 动态带版本号、说明一键安装，
且每次 CI 用 `gh release edit` 刷新 notes。
B 站接口、二维码、登录、播放器、弹幕、投稿、Shorts 均未改动。
版本 0.2.3-beta → 0.2.4-beta（三段规则的小改）。

LiveContainer 官方深链文档：
https://livecontainer.github.io/zh-CN/docs/guides/sources
