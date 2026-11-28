# PiliPlay · iOS（原生 SwiftUI）

真的原生 SwiftUI 客户端，不依赖 Flutter 引擎。
布局参考侧边栏 / 顶部胶囊标签栏两种形态（Liquid Glass 观感），
**纯深色底、不使用彩色渐变背景**。

## 功能（按当前 Flutter 版对齐）

- 五个 tab：首页 / 动态 / 历史记录 / 我的 / 搜索
- 首页：推荐、热门、大家都在搜；排行榜（分区）
- 搜索：热搜、联想、综合/播放/最新/弹幕/收藏排序、五档时长筛选
- 视频详情：分P、简介、三连、评论楼中楼、相关推荐、UP 主入口
- 播放：AVPlayer 清晰度 / 倍速 / 全屏，Canvas 弹幕（透明度/字号/区域）
- 登录：二维码 + Cookie 导入，凭据进 Keychain
- 我的：个人信息、收藏夹、历史、设置、赞助、下载到本机、关于
- 设置：主题、导航布局、默认清晰度/倍速、弹幕、SnapAny Key、缓存清理
- **下载到本机**：SnapAny 网页版 / 官方 REST API → Documents/PiliPlay Downloads

## Core 未改动

`BiliClient` / `WBI` / `MD5` / `DeviceIdentity`（buvid 激活、bili_ticket、
dm_img）/ `CredentialStore` / `Endpoints` / `Models` / `LoginView`
保持上游实现，本轮只在 Views 与 Services 层扩展。

## Liquid Glass 实现说明

CI 的 macOS-15 runner 是 Xcode 16 / iOS 18 SDK，没有 iOS 26 的
`.glassEffect(...)`。`Shared/Glass.swift` 用 `.ultraThinMaterial` +
半透明粉色高亮 + 细描边 + 柔和阴影还原观感，部署目标 iOS 17。
换到 Xcode 26 后可平滑替换成系统 API，布局代码不用改。

## 下载到本机

- 网页版：复制 B 站链接 → 打开 `https://snapany.com/zh/bilibili` → 粘贴解析 → 保存
- 官方 API：`POST https://api.snapany.com/openapi/v1/extract/post`
  （`Authorization: Bearer <你的 Key>`），返回 `medias[].resource_url`，
  App 下载到 Documents 后通过系统分享菜单「存储到文件」
- 桌面脚本：`python3 scripts/snapany_download.py <BV号> -o ~/Downloads`

Key 由用户自己在 `platform.snapany.com` 创建（50 次免费额度），
只存本机 UserDefaults，不上传、不内置。不伪造登录态、不绕过会员鉴权。

## 构建

```bash
brew install xcodegen
cd ios-swiftui && xcodegen generate
xcodebuild archive -project PiliPlay.xcodeproj -scheme PiliPlay \
  -configuration Release -destination 'generic/platform=iOS' \
  -archivePath build/PiliPlay.xcarchive CODE_SIGNING_ALLOWED=NO
bash scripts/build_unsigned_ipa.sh \
  build/PiliPlay.xcarchive/Products/Applications/PiliPlay.app \
  PiliPlay_ios_unsigned.ipa
```

GitHub Actions（`.github/workflows/ios.yml`）会自动跑算法自检、
静态检查、Archive、打包未签名 IPA 与 AltStore 源。

## 已知差异

直播、番剧、双语字幕、弹幕屏蔽规则全集、应用内离线缓存等
仍在 Flutter 版；两端本地设置与登录态不共享。
