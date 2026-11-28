<div align="center">
  <img width="160" height="160" src="assets/images/logo/logo.png" alt="SmoothBili">
  <h1>SmoothBili · 哔哩滑滑</h1>
  <p><b>无广告 · 不追踪 · 非盈利</b> 的第三方哔哩哔哩客户端</p>
</div>

---

## 这是什么

本仓库是 **[PiliNara](https://github.com/Starfallan/PiliNara)** 的定制分支，而 PiliNara 又是
**[PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus)** 的增强 Fork。
三个项目都是 Flutter 写的开源 B 站客户端，**完整保留上游全部功能**，本项目只做品牌与分发的定制。

首页三 Tab（首页 / 动态 / 媒体库）、直播、番剧、私信、消息、稍后再看、离线缓存、多账号、
应用内小窗、双语字幕、合并弹幕、高能进度条、弹幕屏蔽规则、推荐/动态/评论过滤、
自定义 CDN 节点、平板键盘控制……全部来自上游，详见
[PiliNara README 改动清单](https://github.com/Starfallan/PiliNara#改动说明未来计划)。

> 为什么基于源码而不是另写一套：上游约 **1753 个文件、1446 个 Dart 文件**，
> 功能量远超一个从零起步的轻量客户端。想要「像 PiliNara」，最诚实的方式就是用它。

## 本分支做了什么

| 项 | 改动 |
|---|---|
| 应用名 | `PiliNara` → **SmoothBili · 哔哩滑滑** |
| iOS 显示名 | `哔哩滑滑` |
| iOS Bundle ID | `com.example.pilinara` → `com.smoothbili.flutter`（可与上游共存） |
| 图标 | 全部 iOS AppIcon 尺寸 + 应用内 logo 重新生成 |
| 关于页 | 改为本项目说明，新增「赞助开发者」入口（AlipayHK 收款码） |
| 出包 | 重写 iOS workflow：未签名 IPA + GitHub Release + AltStore/SideStore 源 |
| 文档 | 本 README 与 `NOTICE.md`（署名与许可说明） |

**没有改动**：`pubspec.yaml` 里的 Dart 包名 `PiliPlus` 保留 —— 1446 个 Dart 文件
全部使用 `import 'package:PiliPlus/...'`，改包名会让整个工程编译失败。
这只是内部包名，用户不可见。各功能实现、接口策略、播放器一律保持上游原样，便于后续同步上游更新。

## 许可与署名（重要）

- 上游许可证：**GPL-3.0**。本仓库同样采用 GPL-3.0，见 [`LICENSE`](LICENSE)。
- 完整署名与修改说明见 [`NOTICE.md`](NOTICE.md)。
- 若你要再分发（包括 IPA），需同样以 GPL-3.0 提供对应源码，并保留上述署名。
- 与现有 Web 版仓库 [`smoothbili`](https://github.com/wcvjk8tnz8-create/smoothbili)
  （Next.js / SwiftUI，AGPL-3.0）是**两个独立仓库、两套许可证**，互不混用。

## iOS 安装

Release 里提供 **`SmoothBili_ios_*.ipa`**，为**未签名**构建（约 25 MB），
不含任何证书，需由你自己的 Apple ID 签名：

1. 用 **AltStore / SideStore / Sideloadly** 打开 IPA，填入自己的 Apple ID 安装
2. iOS 16+ 开启「设置 → 隐私与安全性 → 开发者模式」
3. 「设置 → 通用 → VPN 与设备管理」里信任你的 Apple ID
4. 免费签名 **7 天**有效；把 Release 里的 `smoothbili-source.json` 加为 AltStore / SideStore 源可订阅更新

也可在 Actions 里手动触发「SmoothBili · iOS」自行构建，或 push `ios-v*` tag 自动发 Release。

> 只安装自己构建或从本仓库 Release 下载的 IPA。来路不明的修改版可能窃取账号信息。
> 建议用**备用 Apple ID** 签名，登录 B 站时也建议使用备用账号。

## 赞助

永久免费、无广告、非盈利，赞助不解锁任何特权。AlipayHK 收款码在
「设置 → 关于 → 赞助开发者」里，图片源文件 `assets/images/alipayhk.png`。

## 免责声明

本项目仅供个人学习和测试使用，与哔哩哔哩官方无任何关联，未获其授权或认可。
所用 API 均来自官方网站公开接口，**不提供任何破解内容，不解锁大会员画质或付费内容**。
站内视频、封面、弹幕等版权归哔哩哔哩及原作者所有。
使用第三方客户端登录账号存在风控可能，请自行评估。

在此致敬 [PiliPlus](https://github.com/bggRGjQaUbCoE/PiliPlus) 原作者与
[PiliNara](https://github.com/Starfallan/PiliNara) 作者的无私奉献。
