# 版本规则 · Beta 渠道

所有版本一律 **beta**，没有正式版。VERSION 是唯一真源。

| 级别 | 命令 | 例 |
|---|---|---|
| 小改动 | `python3 scripts/bump.py small` | `0.1.0.1-beta` → `0.1.0.2-beta` |
| 大改动 | `python3 scripts/bump.py major` | `0.1.0.2-beta` → `0.1.1-beta` |
| 超大改动 | `python3 scripts/bump.py huge` | `0.1.1-beta` → `0.2.0-beta` |

映射：
- `VERSION` / `version.json`：完整四段 + `-beta`
- `pubspec.yaml`：Flutter 只认三段 + build，写 `0.1.0+N`
- tag：`ios-v<VERSION>` / `android-v<VERSION>`
- IPA：`PiliPlay_ios_<VERSION>.ipa`
- APK：`PiliPlay_android_<VERSION>_<abi>.apk`
- 关于页：`… · Beta`

当前：**0.2.0-beta**（超大改动：顶栏快捷导航 + 内置 Kazumi + 搜索修卡；0.1.2.7-beta 为底栏模式补回常驻搜索键；0.1.2.6-beta 为悬浮 / 满宽底栏都给内容腾空间、开关即时生效；0.1.2.5-beta 为 Shorts 评论全量分页 + 楼中楼；0.1.2.4-beta 为横屏 / 平板也用胶囊底栏；0.1.2.3-beta 为恢复 iOS 二级页面侧滑返回；0.1.2.2-beta 为自动进入 Shorts 预设关闭、可在设置里开启；0.1.2.1-beta 为抖音互动，0.1.2-beta 为 Shorts 模式，0.1.1-beta 为投稿与规则引擎）。
