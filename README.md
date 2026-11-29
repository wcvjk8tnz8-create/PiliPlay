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

当前版本 **0.2.1.1**（完整记录见 [`VERSIONING.md`](VERSIONING.md)）。

```bash
python3 scripts/bump.py small    # 小改动 → 0.0.1.1
python3 scripts/bump.py major    # 大改动 → 0.0.2
python3 scripts/bump.py huge     # 超大改动 → 0.3.0
```

版本机制只作用于 `PiliPlay`；`smoothbili` Web 仓库已废弃归档，不再参与迭代。

---

> **注意**：`smoothbili` Web 仓库已废弃归档，本项目是唯一活跃仓库。

## 0.2.1.1 修复：开屏白屏

0.2.1 装起来开屏只剩一片暗紫渐变、状态栏在但没有任何内容（用户实机截图确认）。
根因是 `LiquidGlassShell` 两处错误叠加：

1. `LiquidGlassBackgroundPainter` 的 base 是**不透明**深紫线性渐变，
   却被当作「极淡光泽」用 `Positioned.fill` 叠在内容最上层，`intensity`
   只影响彩色光晕、不影响 base → 页面被完全盖住。
2. `Stack` 默认 `StackFit.loose`，`child`（Navigator）是唯一非定位子组件，
   拿到松弛约束而塌陷 —— builder 里套 Stack 的经典白屏坑。

**修法**：改成 `CustomPaint(painter: ..., child: ...)`，painter 天然画在
child 下面、约束原样透传，只画一层底（Scaffold 背景已透明，渐变自然透出）。
另加应急开关 `--dart-define=PILIPLAY_NO_GLASS=true`，万一视图层再出问题，
无需进 UI 关设置即可快速出包。

> 0.2.1 的 IPA / APK 请直接弃用，装 0.2.1.1。

## 单前端（0.2.1）：Flutter + 液态玻璃

| 平台 | 前端 | 构建 |
|---|---|---|
| **iOS** | **Flutter** | `ios.yml`（`flutter build ios`） |
| **Android** | Flutter | `android.yml` |

### 为什么弃用原生 SwiftUI 版

0.2.0 交付的 `ios-swiftui/` 原生工程**一直取不到登录 Cookie**：
B 站新版把 `SESSDATA` / `DedeUserID` 放在扫码轮询响应的
`Set-Cookie` 头里，而那份 SwiftUI 实现只解析了 `data.url` 的查询参数，
且用 `URLSession` 时没有把响应头带回解析层。Flutter 上游已正确合并
两条通道，登录一直正常。

**0.2.1 起 iOS 改回 Flutter，`ios-swiftui/` 目录已从交付中移除。**
二维码、WBI、buvid 激活、bili_ticket、dm_img、登录与凭据全部沿用
Flutter 上游，未做任何改动。

### 液态玻璃（Liquid Glass）观感

按用户给的 CSS 规范逐项复刻，**仍是 Flutter**：

| CSS | Flutter 实现 |
|---|---|
| `.bg` 四团 radial-gradient + linear(160deg) | `LiquidGlassBackgroundPainter` |
| `backdrop-filter: blur(1.5px)` | `BackdropFilter(ImageFilter.blur)` |
| `saturate(170%) brightness(1.08)` | 白色玻璃渐变 + 折射高光近似（BackdropFilter 只直接暴露 blur） |
| `feTurbulence` + `feDisplacementMap` | `LiquidDistortionPainter`：确定性噪声颗粒 + 正弦扰动高光带 |
| `.glass::after` 内阴影 / 高光 | `LiquidGlassSurfacePainter`：两处径向高光 + 1px 内圈描边 |
| 圆形玻璃球 | `LiquidGlassOrb` |
| 顶部胶囊标签栏 | `LiquidGlassCapsuleBar` |

实现文件：
`lib/common/style/liquid_glass.dart`（组件）、
`lib/common/style/liquid_glass_style.dart`（ThemeData）、
`lib/main.dart` 的 `LiquidGlassShell`（全局渐变底 + 折射层）。

**关于页 →「液态玻璃界面」**可即时开关，下方有玻璃球 + 胶囊栏预览。
默认 iOS 开启、Android 关闭（Android 可手动打开）。
仅视图层改动，接口 / 登录 / 二维码 / 播放器 / 数据层不受影响。

### 下载 = 直接到本机（SnapAny）

「下载到本机」通过 SnapAny 网页版或官方 REST API 把 MP4 存到设备文件；
「离线缓存（应用内）」是另一项功能，两条独立、不再混用。
Key 由用户自己在 `platform.snapany.com` 创建，只存本机。
不伪造登录态、不绕过会员鉴权与计费。


## 主题色

统一为 **粉色 `#FB7299`**：

- Flutter：`colorThemeTypes[1]`，`Pref.customColor` 默认值与出厂预设均为 `1`
- iOS：同一套 Flutter 主题下 `SwiftUIStyle` 沿用品牌粉强调色
- Android：图标前景 `#FFFB7299`，应用内保持原有 Material 观感

## 不提供的能力

破解 / 绕过大会员画质、付费内容、鉴权或计费的脚本与实现，一律不提供。
项目永久免费、无广告、非盈利。

