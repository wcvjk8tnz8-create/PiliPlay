<div align="center">
  <img width="160" height="160" src="assets/images/logo/logo.png" alt="PiliPlay">
  <h1>PiliPlay</h1>
  <p><b>无广告 · 不追踪 · 非盈利</b> 的第三方哔哩哔哩客户端</p>
</div>

基于 [PiliNara](https://github.com/Starfallan/PiliNara)（
[PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 的增强分支）定制，
完整保留上游全部功能，只做品牌、默认配置、字体与外部链接兼容层的改动。
Flutter 3.47 + GetX + media_kit，覆盖 Android / iOS / iPad / Windows / macOS / Linux。

---

## 本分支新增了什么

| 能力 | 说明 |
|---|---|
| **出厂推荐设置** | 新装即是维护者调好的一份配置（105 项），无需手动导入。只补齐缺失键，不覆盖用户改动；关于页可一键恢复 |
| **中英文字体分离** | 中文（CJK）一套、英文/数字一套，分别全局指定。利用 Flutter 字形级回退实现，见「关于 → 中英文字体」 |
| **外部链接兼容** | 容器环境下失败自动弹出纯 Flutter 链接卡片（可复制 / 系统打开 / 交给 LiveContainer / 应用内网页），不再「点了没反应」 |
| **品牌统一** | 应用名、图标、iOS 显示名与 Bundle ID、导出文件名、WebDAV 备份名、下载目录、CI 产物名全部改为 PiliPlay |
| **iOS 自动出包** | GitHub Actions 产出未签名 IPA + Release + AltStore/SideStore 源 |

### 与其它客户端的功能对标

调研了 bilimiao、BiliPai、BiliSail、Bilby、PiliAuroraNext、ReBiliClient 等。
上游 PiliPlus / PiliNara 已覆盖绝大多数：

| 功能 | 状态 |
|---|---|
| 动态 / 直播 / 番剧 / 私信 / 消息 / 稍后再看 / 多账号 | ✅ 上游 |
| 离线缓存（分P批量、断点、字幕与弹幕、文件夹管理） | ✅ 上游 |
| 应用内小窗、投屏 DLNA、系统媒体控制、后台音频 | ✅ 上游 |
| 双语字幕、AI 字幕、SponsorBlock、超分 shader | ✅ 上游 |
| 合并弹幕、列表式屏蔽规则、高能进度条 | ✅ PiliNara |
| 推荐/动态/评论过滤、UP 主备注、CDN 节点测速 | ✅ PiliNara |
| WebDAV 设置备份、字体池（按内容去重、ttc） | ✅ 上游 |
| 弹幕/字幕/应用字体自定义 | ✅ 上游 → 本分支扩展为**中英分离** |
| 时光机（按历史日期回看排行） / 对话式 Agent 搜索 | ⚠️ 少数客户端独有，未移植 |

未移植的两项需要额外接口与大量新页面，风险高于收益；上游本身就是同类里
功能覆盖最全的实现，本分支优先把「默认好用」和「容器可用」做扎实。

## 预设设置说明

关于页「恢复 PiliPlay 推荐设置」与首次启动 seed 共用
`lib/utils/default_settings.dart`。刻意排除了三份**个人数据**，
避免所有用户共用同一份导致串号或触发风控：

- `buvid`：设备指纹，应由客户端自行生成
- `blockUserID`：个人黑名单 ID
- `quickFavId`：个人收藏夹 ID

其中包含 `forceInAppLinks: true`（外链兼容默认开启）与
`openInBrowser: false`，所以新装在 LiveContainer 里也不会卡在跳浏览器。

## 中英文字体

「关于 → 中英文字体」里分别选择。原理：把英文/数字字体设为 `fontFamily`
首选，中文字体放进 `fontFamilyFallback`；Flutter 按字形缺字逐字符回退，
于是拉丁字符用第一套、CJK 字符落到第二套。只设一套时也能正常工作。
字体文件在「字体设置」页导入，会自动出现在选择器里。

## LiveContainer 里外链为什么跳不了浏览器

```
普通 App ：系统 → 你的 App（独立进程，Info.plist 被系统识别）
容器环境 ：系统 → LiveContainer 宿主 → 加载 guest IPA（同一进程）
```

系统只认**宿主**的 `Info.plist`，guest 里的
`LSApplicationQueriesSchemes` / `CFBundleURLTypes` 不作数，
`UIApplication.shared` 也属于宿主。LiveContainer 还会 hook guest 的
`openURL`（`TweakLoader/UIKit+GuestHooks.m`），改写成
`livecontainer://open-web-page?url=…` 再弹确认框 —— 框被吞掉时就是「没反应」。

本分支的 `LinkOpener` 不再依赖单一通道：系统浏览器失败后直接推
`LinkCardPage`（纯 Flutter、零原生插件），链接可见可复制，四个按钮
（复制 / 系统打开 / 交给 LiveContainer / 应用内网页）任一失败都不影响页面。
想让 Safari 正常弹出，只能以独立 App 安装（AltStore / Sideloadly）。

## iOS 安装

Release 提供 **`PiliPlay_ios_*.ipa`**（未签名，约 25 MB）：

1. AltStore / SideStore / Sideloadly + 自己的 Apple ID 签名安装
2. iOS 16+ 开启「开发者模式」，在「VPN 与设备管理」信任证书
3. 免费签名 7 天有效；把 `piliplay-source.json` 加为 AltStore/SideStore 源可订阅更新

> Bundle ID 为 `com.piliplay.app`。从旧版本升级会被视为新 App，
> 登录与设置需重新导入 —— 但新装已带推荐设置，通常不必导入。

## 许可与声明

- **GPL-3.0**，完整署名见 [`NOTICE.md`](NOTICE.md)。
- 基于 PiliNara / PiliPlus，与哔哩哔哩官方无任何关联，未获授权或认可。
- 使用官方公开接口，**不提供任何破解内容、不解锁大会员画质或付费内容、
  不提供任何绕过会员限制的工具或脚本**。高画质与付费内容按平台规则显示。
- 本项目永久免费、无广告、非盈利；赞助不解锁任何特权。
- 第三方客户端登录存在账号风控可能，建议使用备用账号。

---

## 数据兼容（PiliNara ⇄ PiliPlus ⇄ PiliPlay）

**底层没有推倒重建**，这是刻意的：项目 1400+ 个 Dart 文件依赖现有
Hive / GetX 结构，重建会让全量编译失败。改在**导入/导出边界**做兼容层
`lib/utils/compat/settings_compat.dart`，效果一样但零风险：

| 能力 | 说明 |
|---|---|
| 导入自动识别 | PiliNara / PiliPlay 三段格式、PiliPlus 旧格式、早期扁平格式 |
| 键别名 | `fontWeight` → 自动补 `appFontWeightV2`（旧键保留，弹幕字重仍复用） |
| 脏数据容错 | 类型不符的键直接丢弃，交由出厂推荐设置补齐，不会导入后崩溃 |
| 双格式导出 | 关于页「导出设置（PiliPlus 兼容）」会剔除 PiliNara 专有键 |
| 登录信息 | 结构两边一致，保持原样 |
| **二维码模块** | **按要求完全不动** |

三个项目的 Hive box 名（`setting` / `video` / `localCache`）本就相同，
所以互导不需要迁移数据库，只需处理键差异。

## 安卓

`.github/workflows/android.yml` 原生支持，`flutter build apk --release --split-per-abi`
产出 `PiliPlay_android_<版本>_<abi>.apk`（arm64-v8a / armeabi-v7a / x86_64）。
应用内本来就有下载功能（分P批量、断点续传、字幕与弹幕一起存）。

另附 `scripts/piliplay_download.py` 给桌面端批量用：

```bash
export PILIPLAY_SESSDATA='你自己的 SESSDATA'
python3 scripts/piliplay_download.py BV1xx411c7mD --list-quality
python3 scripts/piliplay_download.py BV1xx411c7mD -q 64 -o ./out
```

**边界**：只用你自己的登录态调公开播放接口，接口按账号权限返回什么清晰度
就下什么；不伪造会员身份、不篡改 vip 参数、不绕过鉴权或计费，
**不提供任何解锁大会员画质的能力**。

## 「系统浏览器」还是跳回应用内 —— 真相

这不是代码 bug，是 LiveContainer 的宿主行为，代码侧无法强制改成 Safari：

```
guest 调 openURL
  → 被宿主 hook 改写为 livecontainer://open-web-page?url=...
  → 宿主弹确认框
  → 默认选中「在当前 guest app 打开」/ 或开了
    LCOpenWebPageWithoutAsking 且默认当前 guest
  → 链接重新回到本 App 的网页里
```

链接卡片页已把这个流程和三种可行做法写进 UI，并把按钮重排为：
**复制（最可靠）→ 交给 LiveContainer（弹框里选 Safari）→ 尝试系统浏览器
（标了「通常被接管」）→ 应用内网页**。想让「系统浏览器」真正生效，
只能把 IPA 用 AltStore / Sideloadly 装成独立 App。

## 明确不提供的能力

- 破解 / 绕过大会员画质、付费内容、鉴权或计费的脚本与思路
- 伪造会员身份、篡改接口参数以越权取流
- 时光机（按历史日期回看）、对话式 Agent 搜索：需额外接口与整套新页面
- 在 LiveContainer 里强制系统 Safari 弹出：受宿主限制

项目永久免费、无广告、非盈利；GPL-3.0，署名见 `NOTICE.md`。

---

## 版本

当前版本 **0.1.0**（完整记录见 [`VERSIONING.md`](VERSIONING.md)）。

```bash
python3 scripts/bump.py small    # 小改动 → 0.0.1.1
python3 scripts/bump.py major    # 大改动 → 0.0.2
python3 scripts/bump.py huge     # 超大改动 → 0.1.0
```

版本机制只作用于 `PiliPlay`；`smoothbili` Web 仓库已废弃归档，不再参与迭代。

---

> **注意**：`smoothbili` Web 仓库已废弃归档，本项目是唯一活跃仓库。

## iOS 视觉风格（仍是同一套 Flutter）

**iOS 和 Android 共用一份 Flutter 代码库**，没有第二个原生前端。
区别只在**视图层的 ThemeData**：

| 平台 | 观感 |
|---|---|
| iOS | SwiftUI 风格（磨砂导航栏、连续圆角分组、无墨水波纹、胶囊按钮、细分隔线） |
| Android | 保持原有 Material / Flutter 观感 |

实现位于 `lib/common/style/swiftui_style.dart`（ThemeData 二次整形）与
`lib/common/widgets/swiftui/sections.dart`（可选的大标题 / 分组 / 行组件），
由 `ThemeUtils.getThemeData` 在返回前调用。`关于 → SwiftUI 风格界面` 可手动切换，
默认 iOS 开启、Android 关闭。

**明确未改动**：`lib/http/`、WBI 签名、buvid 激活、bili_ticket、dm_img、
`lib/pages/login/` 与二维码、`lib/utils/accounts*`、播放器 / 弹幕数据层、
Hive 结构与设置导入兼容层。二维码与登录流程保持上游 PiliNara / PiliPlus 原样。

> 更正：先前一度加入了独立的 `ios-swiftui/` 原生工程并切换了 iOS 构建链，
> 那不是本项目的方向，已移除；iOS 出包恢复为 `flutter build ios`。

## 修复：切换视频时短暂显示上一个视频 / 下载入口

**切换视频残影**：`setDataSource` 复用同一个 Player / VideoController，
`player.open()` 异步加载新片期间纹理里仍是上一视频的最后一帧，于是
「切换后先看到上一个视频，加载完才变成下一个」。

修复：`PlPlayerController.frameMasked`（`ValueNotifier<bool>`）在
`setDataSource` 开头置 true，`player.open()` 后打开解除许可，新片
`stream.videoParams` 给出有效尺寸时解除（6 秒兜底防死锁）。
`SimpleVideo` 新增可选 `mask`，被遮挡时**仍渲染 Texture**、只叠一层
不透明底色 —— 卸载 Texture 会切断原生 `VideoOutput.Resize` 链，
反而回到上一轮修过的首帧黑屏死锁。主播放器与小窗都接入。

**下载入口**：之前只有「⋮ 菜单 → 缓存视频」和简介操作行里一个叫
「缓存」的小图标，一排 7~8 个图标里很难找。现在：

- 播放器顶栏（普通态 / 全屏态）各加一个直达「下载视频」按钮
- 简介页操作行下方加一条显眼的「下载视频 · 可选分P与清晰度」按钮
- 全仓文案统一为「下载」（UGC / PGC / ⋮ 菜单）
- 下载调用仍是 `onDownload`，功能与下载服务一行未改

> **明确未改动**：接口、WBI 签名、buvid 激活、bili_ticket、dm_img、
> 二维码、登录、凭据、数据层、设置兼容层、下载服务本身。

## 修复：视频有时黑屏、切小窗才显示画面

这是自 PiliNara / media-kit fork 继承的首帧可见性竞态，不是解码或网络问题。

**根因**：fork 的 `SimpleVideoState._visible` 只在 `initState` 读一次
`player.state.width/height`，之后仅靠 `player.stream.size` 翻转，且翻转时
只 `rect.notifyListeners()` 而不 `setState`。`size` 是普通广播流、不重放
当前值：widget 挂载晚于 size 事件时（复用 Player、切清晰度、小窗恢复等
时序）事件永久丢失 → build 一直返回空 `SizedBox` → 没有 `Texture` →
原生端不触发 `VideoOutput.Resize` → `controller.rect` 一直为 null → 死锁式
黑屏。切小窗会新建 `SimpleVideo` State 重新 `initState`，才读到有效尺寸，
所以表现为「切到小窗才显示画面」。

**修复**：`lib/plugin/pl_player/widgets/simple_video.dart` 是同名同 API 的
本地修复版，三处引用（`view.dart` / `pip_mini_video_content.dart` /
`gallery_viewer.dart`）只改了 import：

- `_visible` 初值同时看 `state.width/height` 与 `state.videoParams`
- 订阅 `stream.size` + `stream.videoParams`，任一变化都 `setState`
- 首帧后 post-frame 复判 + 最多 4 次 350ms 保底重试
- **关键**：有 textureId 且确认有视频输出时，即使 rect 还没到也渲染
  `Texture`（父级约束 / 16:9 兜底尺寸），让原生端触发 Resize 回填 rect，
  打破「没有 Texture 就没有 rect」的死锁
- 保留 1×1 rect 时盖 fill 色的原行为

> 未改动 `androidAttachSurfaceAfterVideoParameters`（保持上游值）。
> fork 注释指出该值为 false 时首帧可能画成纯色，但 videoParams 到达后会
> 重设 surface 尺寸并恢复，不是「持续黑屏到切小窗」的原因；动它反而有
> 引入解码器 / vo 时序回归的风险。

**明确未改动**：接口、WBI 签名、buvid、bili_ticket、dm_img、二维码、
登录、凭据、数据层、播放器控制器。

## 主题色

统一为 **粉色 `#FB7299`**：

- Flutter：`colorThemeTypes[1]`，`Pref.customColor` 默认值与出厂预设均为 `1`
- iOS：同一套 Flutter 主题下 `SwiftUIStyle` 沿用品牌粉强调色
- Android：图标前景 `#FFFB7299`，应用内保持原有 Material 观感

## 不提供的能力

破解 / 绕过大会员画质、付费内容、鉴权或计费的脚本与实现，一律不提供。
项目永久免费、无广告、非盈利。

