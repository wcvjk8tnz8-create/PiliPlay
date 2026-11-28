# PiliPlay iOS · 原生 SwiftUI 前端

这是 **iOS 的交付前端**，用 SwiftUI 从零写的原生客户端，不依赖 Flutter。
Android 与桌面端继续使用仓库里的 Flutter 代码库（PiliNara / PiliPlus 分支）。

## 为什么要分成两套

| 平台 | 前端 | 构建工作流 | 代码位置 |
|---|---|---|---|
| iOS | **SwiftUI 原生** | `.github/workflows/ios.yml` | `ios-swiftui/` |
| Android / Windows / Linux / macOS | Flutter | `android.yml` 等 | `lib/` |

Flutter 代码库功能最全，但 iOS 交付改走 SwiftUI 后：
- 启动、列表滚动、手势与系统控件更贴合 iOS
- 不依赖 Flutter SDK 补丁链，iOS 构建链更短
- 代价：SwiftUI 版功能覆盖少于 Flutter 版（见下）

## 功能

已有：首页推荐 / 热门、搜索（联想、排序、时长）、全站与分区排行榜、
视频详情（分P、简介、UP 主入口、相关推荐、评论与楼中楼）、
AVPlayer 播放（清晰度 / 倍速 / 全屏 / 后台音频）、
`CATextLayer` 弹幕（透明度、字号、显示区域、seek 重建）、
点赞 / 投币 / 收藏、扫码登录、Cookie 导入、Keychain 凭据、
观看历史、收藏夹、设置、赞助页、UP 主空间。

底层对齐 PiliPlus 的四层风控：WBI 签名、buvid 激活、bili_ticket、dm_img 参数。
**二维码与登录模块按要求保持原样。**

暂未覆盖（Flutter 版有）：动态、直播、番剧、私信、离线缓存、
双语字幕、合并弹幕、WebDAV 备份、CDN 节点测速等。

## 数据说明（重要）

SwiftUI 用 `UserDefaults` + `Keychain`，Flutter 用 Hive。
**两端本地设置与登录态不共享**，这是两套不同前端的必然结果。
Flutter 侧已实现 PiliNara ⇄ PiliPlus 设置兼容层（见根目录 README）；
SwiftUI 侧设置独立，登录后凭据只存在本机 Keychain。

## 构建

```bash
brew install xcodegen
cd ios-swiftui && xcodegen generate
xcodebuild archive -project PiliPlay.xcodeproj -scheme PiliPlay \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath build/PiliPlay.xcarchive \
  CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO
bash scripts/build_unsigned_ipa.sh \
  build/PiliPlay.xcarchive/Products/Applications/PiliPlay.app \
  PiliPlay_ios_unsigned.ipa
```

CI 会自动跑 `tests/AlgorithmTests.swift`（WBI / MD5 对拍）与
`scripts/static_check.py`，再归档出未签名 IPA。

## 主题色

`#FB7299`，定义在
`PiliPlay/Resources/Assets.xcassets/AccentColor.colorset/Contents.json`
（浅色 / 深色各一套），与 Flutter 端 `colorThemeTypes[1]`、
Web 端 `--brand` 完全一致。

## 安装

Release 的 IPA 未签名，用 AltStore / SideStore / Sideloadly + 自己的
Apple ID 签名安装；iOS 16+ 需开启开发者模式并信任证书，免费签名 7 天。
