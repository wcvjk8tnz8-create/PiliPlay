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

> Bundle ID 为 `com.piliplay.app`。从旧版 SmoothBili 升级会被视为新 App，
> 登录与设置需重新导入 —— 但新装已带推荐设置，通常不必导入。

## 许可与声明

- **GPL-3.0**，完整署名见 [`NOTICE.md`](NOTICE.md)。
- 基于 PiliNara / PiliPlus，与哔哩哔哩官方无任何关联，未获授权或认可。
- 使用官方公开接口，**不提供任何破解内容、不解锁大会员画质或付费内容、
  不提供任何绕过会员限制的工具或脚本**。高画质与付费内容按平台规则显示。
- 本项目永久免费、无广告、非盈利；赞助不解锁任何特权。
- 第三方客户端登录存在账号风控可能，建议使用备用账号。
