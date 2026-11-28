# NOTICE — 署名与许可说明

## 项目谱系

| 项目 | 地址 | 许可 |
|---|---|---|
| PiliPlus（上游） | https://github.com/bggRGjQaUbCoE/PiliPlus | GPL-3.0 |
| PiliNara（直接来源） | https://github.com/Starfallan/PiliNara | GPL-3.0 |
| **SmoothBili（本仓库）** | https://github.com/wcvjk8tnz8-create/smoothbili-flutter | **GPL-3.0** |

本仓库由 `Starfallan/PiliNara` 的 `main` 分支 fork 而来（commit `eca9c04eb59e`），
在其之上做定制。PiliNara 本身基于 `bggRGjQaUbCoE/PiliPlus`。
在此向两个项目的原作者及所有贡献者致谢。

## 本仓库的修改

1. 应用显示名改为 `SmoothBili · 哔哩滑滑`（`lib/common/constants.dart`、
   `ios/Runner/Info.plist`、桌面端配置）。
2. iOS `PRODUCT_BUNDLE_IDENTIFIER` 改为 `com.smoothbili.flutter`，以便与上游共存安装。
3. 替换全部 iOS AppIcon 尺寸及 `assets/images/logo/logo.png`。
4. `lib/pages/about/view.dart`：修改副标题，新增「赞助开发者」入口，展示
   `assets/images/alipayhk.png`（AlipayHK 收款码）。
5. 重写 `.github/workflows/ios.yml`，新增 `scripts/report_build_failure.py` 与
   `scripts/make_altstore_source.py`；其余工作流仅调整产物文件名。
6. 重写 `README.md` / `README.en.md`，新增本文件。

**未改动**：所有业务功能代码、B 站接口实现、播放器与弹幕逻辑，以及
`pubspec.yaml` 中的 Dart 包名 `PiliPlus`（1446 个 Dart 文件依赖此包名，
改动会导致编译失败；它只是内部包名，用户界面不可见）。

7. 替换 `ios/Runner/Assets.xcassets/LaunchImage.imageset/` 全部 6 张启动屏图
   （浅色/深色 × 1x/2x/3x），并提供透明底 logo 素材；
   `assets/images/logo/logo*.png` 同步改为透明底。
8. 新增 `lib/utils/link_opener.dart`，并修改 `lib/utils/page_utils.dart`、
   `lib/utils/storage_key.dart`、`lib/utils/storage_pref.dart`、
   `lib/pages/about/view.dart`、`ios/Runner/Info.plist`，用于兼容
   LiveContainer 等容器环境下的外部链接跳转（详见 README）。

## 许可义务

- 本仓库整体以 **GPL-3.0** 发布，原 [`LICENSE`](LICENSE) 文件完整保留。
- 任何再分发（含编译后的 IPA / APK）都需遵守 GPL-3.0：提供对应源代码、
  保留版权与许可声明、并明确标注修改。
- 上游项目各自的版权声明、第三方依赖许可（见 `assets/shaders/LICENSE`、
  `lib/utils/accounts/account_manager/LICENSE`、`assets/danmaku_merge/NOTICE.pakku`）
  均原样保留。

## 与 SmoothBili Web 仓库的关系

另有独立仓库 `smoothbili`（Next.js Web 客户端 + SwiftUI 原生客户端，AGPL-3.0）。
本仓库与其**代码不共享、许可证不同**（此处为 GPL-3.0），请勿混用或互相套用许可条款。

## 第三方内容

本项目通过 B 站公开接口读取并展示视频、封面、弹幕等内容，
版权归哔哩哔哩及原作者所有。本项目不存储、不二次分发任何站内内容，
不提供任何破解或绕过会员限制的能力。
