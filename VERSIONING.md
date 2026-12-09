# 版本规则 · Beta 渠道

所有版本一律 **beta**，没有正式版；**只有三段，没有第四段**。
`VERSION` 是唯一真源。

| 级别 | 命令 | 规则 | 从 0.2.1-beta 起 |
|---|---|---|---|
| 小改动 | `python3 scripts/bump.py small` | 第三段 +1 | `0.2.2-beta` |
| 大改动 | `python3 scripts/bump.py major` | 第二段 +1，第三段清零 | `0.3.0-beta` |
| 超大改动 | `python3 scripts/bump.py huge` | 第一段 +1，其余清零 | `1.0.0-beta` |

`python3 scripts/bump.py status` 可一次预览三种下一版。

## 派生文件（由 bump.py 同步，CI 校验）

- `version.json`：major/minor/patch/build/platform/tag
- `lib/version_info.dart`：**应用内显示唯一来源**
- `pubspec.yaml`：`versionName+build`，versionName 必须等于 VERSION 三段
- tag：`ios-v<VERSION>` / `android-v<VERSION>`
- IPA：`PiliPlay_ios_<VERSION>.ipa`
- APK：`PiliPlay_android_<VERSION>_<abi>.apk`
- 关于页：`0.2.1-beta · build <git count>`

build 号单调递增（覆盖安装不能被判降级）；CI 里 `build.ps1` 会用
`git rev-list --count` 再覆盖一次，仓库静态值只作真源记录。

## 为什么取消第四段 / 为什么加校验

旧规则里小改动挂第四段（`0.1.0.1` → `0.1.0.2`），而 Flutter 只认
三段 + build。当时 `pubspec.yaml` 的 versionName 长期写死成 `0.1.0`，
只递增 build 号；关于页又显示 `BuildConfig.versionName`（CI 从 pubspec
注入，Android 还会追加 commit hash）。结果：

```
VERSION = 0.1.2.7-beta      关于页 = 0.1.0+231 · Beta
VERSION = 0.2.1.x           关于页 = 0.2.0   ← 第三段永远不 +1
```

这就是「知道第四位没有，但第三位没变成 1」的根因：**显示源与
VERSION 脱节**，不是第四段被吃掉。

现在三段规则下，小改动直接改第三段，`pubspec` 同步跟着变；
再加 `scripts/check_version.py` 在**任何构建之前**强制校验
`VERSION / version.json / lib/version_info.dart / pubspec.yaml / 关于页`
五处一致，不一致直接 CI 失败，不再靠人肉同步。

当前：**0.2.4-beta**（更新源改 PiliPlay + LiveContainer 快捷安装；0.2.3-beta 为 Android universal 包 + targetSdk 35 修 S20 FE 不兼容；0.2.2-beta 为修投稿 preupload 新字段 + 转载来源；0.2.1-beta 为版本规则改为三段 + 修显示脱节；0.2.0-beta 为顶栏快捷导航 + 内置 Kazumi + 搜索修卡；0.1.2.7-beta 为底栏模式补回常驻搜索键；0.1.2.6-beta 为悬浮 / 满宽底栏都给内容腾空间；0.1.2.5-beta 为 Shorts 评论全量分页 + 楼中楼；0.1.2.4-beta 为横屏也用胶囊底栏；0.1.2.3-beta 为恢复二级页面侧滑返回；0.1.2.2-beta 为自动进入 Shorts 预设关闭；0.1.2.1-beta 为抖音互动，0.1.2-beta 为 Shorts 模式，0.1.1-beta 为投稿与规则引擎）。
