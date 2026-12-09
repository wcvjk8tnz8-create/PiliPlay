# PiliPlay · 0.2.4-beta

> **Beta 渠道**：所有版本、tag、IPA / APK 文件名都带 `-beta`。
> 小改 `0.2.5-beta` / 大改 `0.3.0-beta` / 超大改 `1.0.0-beta`。
> 版本只有三段（第四段已取消），关于页显示与 `VERSION` 同源，由 `scripts/check_version.py` 在 CI 强制校验。

## 0.2.4-beta：更新源改 PiliPlay + LiveContainer 快捷安装

截图里的「发现新版本 `2.2.1 -[Tsaritsa] - 2026-12-09`」是
**PiliNara 上游**的 Release —— `Api.latestApp` 一直硬编码
`Starfallan/PiliNara/releases`。现在改成读 **PiliPlay 本仓库**。

| 改动 | 说明 |
|---|---|
| 数据源 | `api.github.com/repos/wcvjk8tnz8-create/PiliPlay/releases` |
| 按平台筛 tag | 本仓库两端分开打 tag：iOS 只取 `ios-v*`，Android 只取 `android-v*`，不会拿安卓包弹给 iOS |
| 版本判定 | 用 tag 里的三段版本号与 `VersionInfo.version` 比较；不再拿 Release 的 `created_at` 跟编译时间比（后者会因「先编译、后发 Release」把刚装的版本误报成有新版本） |
| 弹窗标题 | `🎉 发现新版本 · PiliPlay`，并标明来源与查看本版 Release 的入口 |

### LiveContainer 快捷安装

LiveContainer 3.3.0+ 官方深链：

```
livecontainer://install?url=<IPA 直链>        ← 一键安装
livecontainer://source?url=<piliplay-source.json>  ← 加入订阅源
```

「发现新版本」弹窗（iOS）新增三个按钮：**LiveContainer 安装** /
**加入 LC 源** / **复制 IPA 直链**；关于页也加了常驻入口
「LiveContainer 快捷安装」，不用等更新弹窗也能导入。

因为 PiliPlay 本身常跑在 LiveContainer 的 guest 进程里，宿主可能
hook 掉 `openURL`，所以**每个按钮都先把对应深链复制到剪贴板再尝试
打开**：容器没弹出时，直接粘到 Safari，或在 LiveContainer
「My Apps → + → 从 URL 安装」粘贴 IPA 直链即可。

`ios.yml` 的 Release notes 也改成动态带版本号，并每次 CI 刷新，
不再固定显示 0.1.0.1-beta 的旧文案。

只改 `lib/http/api.dart`（一行）、`lib/common/constants.dart`、
`lib/utils/update.dart`、`lib/pages/about/view.dart`、
`.github/workflows/ios.yml`；B 站接口、二维码、登录、播放器、
弹幕、投稿、Shorts 全部未动。版本按三段规则算小改：
`0.2.3-beta → 0.2.4-beta`。

---

## 0.2.3-beta：修 Galaxy S20 FE「应用不兼容」

S20 FE 是 **arm64-v8a**（Snapdragon 865 / Exynos 990），系统 Android
10~13。Release 里三个 split APK 并列，一旦点到 `x86_64`（模拟器专用）
或 `armeabi-v7a`，包管理器就会报
`INSTALL_FAILED_NO_MATCHING_ABIS` → 界面显示「应用与设备不兼容」。

不靠你判断 CPU 了：

| 包 | 适用 |
|---|---|
| **`_universal.apk` · 推荐** | **全部设备，一个包通吃**，Release 里排第一位 |
| `arm64-v8a` | S20 FE / 2019 后绝大多数手机（体积更小） |
| `armeabi-v7a` | 很老的 32 位手机 |
| `x86_64` | 仅 Android 模拟器 / x86 平板，真机会报不兼容 |

CI 现在 `flutter build apk --release` 与 `--split-per-abi` 各跑一次
（第二次 Gradle 增量构建很快），同时产出 universal 与三个分包；
Release notes 与 artifact 都把 universal 排第一。

顺带把 `android/app/build.gradle.kts` 的 `targetSdk` 由 **37**（未来 API
预览）降到 **35** —— 部分老设备 / Play Protect 会对 targetSdk 远高于
系统版本的包给出「不兼容 / 专为新版 Android 设计」提示。
`compileSdk` 保持 37 不变；`minSdk` 仍用 Flutter 默认（21~24，远低于
S20 FE 的 API 29+），不动以免触发依赖的 manifest merger 冲突。

只改 `android/app/build.gradle.kts` 与 `.github/workflows/android.yml`；
Dart 代码、底层接口、二维码、登录、播放器、弹幕、投稿修复全部未动。
版本按三段规则算小改：`0.2.2-beta → 0.2.3-beta`。

---

## 0.2.2-beta：修「投稿不了视频」

截图报错 `preupload 未返回地址：{OK: 1, auth: ..., endpoint: ...}` ——
其实 **B 站已经成功返回了所有上传参数**，只是新版 preupload
（`probe_version 20221109`）不再给 `url` 字段，改成：

```
endpoint   //upos-cs-upcdnbda2.bilivideo.com
endpoints  [多条 CDN 线路]
cdn        %2F%2Fupos-cs-upcdnbda2.bilivideo.com
upos_uri   upos://ugcever/n261129ad2ms81rixtjdh37i3hx4i64x.mp4
put_query  os=upos&profile=ugcupos%2Fbup
auth       ak=...&sign=...
```

旧实现只读 `pd['url']`，判空后直接把整个响应 dump 出来。现在按官方
UPOS 协议拼上传地址，并兼容老版 `url` 响应：

```
https:{endpoint}/{upos_uri 去掉 upos://}?{put_query}
```

| 步骤 | 修法 |
|---|---|
| preupload | 校验 `OK==1` / `auth`，`endpoint`/`endpoints`/`cdn` 归一化（`//`、`/`、编码过的 `%2F%2F` 都转成 `https://`） |
| init | `…?uploads&output=json`，**多条 CDN 线路逐个重试**，失败信息带具体 host 与 HTTP 码 |
| 分片 PUT | `chunk` 改回 **0 起**（之前是 1 起）；保留 `put_query`，不再把 base 的 query 丢掉 |
| finish | `output=json&name=…&profile=…&uploadId=…&biz_id=…`，校验 `OK==1` |
| 提交 | 视频已传完但稿件被拒时，明确提示「视频已上传，但提交稿件失败(code)」 |

顺手补了**转载来源**：截图里选的是「转载」，而 `add/v3` 的 `source`
必填。现在选转载会出现「转载来源（必填，原视频链接）」输入框，
没填不会发起上传。

只改 `lib/http/creative_upload.dart` 与 `lib/pages/upload/view.dart`；
底层 `lib/http/` 其余接口、二维码、登录、播放器、弹幕、快捷导航、
Kazumi 同步全部未动。版本按新规则算小改：`0.2.1-beta → 0.2.2-beta`。

---

## 0.2.1-beta：版本规则改三段 + 修显示脱节

**新规则**（全部 `-beta`，只有三段）：

| 级别 | 规则 | 从当前起 |
|---|---|---|
| 小改 | 第三段 +1 | `0.2.2-beta` |
| 大改 | 第二段 +1，第三段清零 | `0.3.0-beta` |
| 超大改 | 第一段 +1，其余清零 | `1.0.0-beta` |

**为什么之前第三位不会变**：关于页原本显示
`${BuildConfig.versionName}+${BuildConfig.versionCode} · Beta`，而
`versionName` 由 `lib/scripts/build.ps1` 从 `pubspec.yaml` 注入
（Android 还会追加 commit hash）。旧规则小改动只加第四段与 build 号，
`pubspec` 三段长期写死成 `0.1.0`，只有超大改动才改成 `0.2.0` ——
于是 `VERSION = 0.1.2.7-beta` 时关于页仍显示 `0.1.0`，推到
`0.2.1.x` 时仍显示 `0.2.0`。不是第四段被吃掉，是**显示源与
VERSION 脱节**。

现在：

- `lib/version_info.dart` 由 `scripts/bump.py` 从 `VERSION` 生成，
  关于页改用它 → `0.2.1-beta · build <git count>`
- `pubspec.yaml` 的 versionName 严格等于 VERSION 三段，build 号单调递增
- 新增 `scripts/check_version.py`，**双平台 CI 构建前**校验
  `VERSION / version.json / version_info.dart / pubspec.yaml / 关于页`
  五处一致，不一致直接失败
- `scripts/bump.py` 重写为三段规则，`status` 可预览三种下一版

底层 `lib/http/`、二维码、登录、播放器、弹幕、快捷导航、Kazumi
同步全部未改动。

---

## 0.2.0-beta：顶栏快捷导航 + 内置 Kazumi + 搜索修卡

**搜索卡顿**：新增搜索键之前带 `parameters: {hintText: ...}`，GetX 要
额外解析路由参数并写全局 `Get.parameters`；侧边栏放大镜是裸
`Get.toNamed('/search')`，两条路径开销不同，所以一个卡一个不卡。
现在所有入口统一走裸路由，大搜索框仍显示默认热搜词，只是不传进搜索页。

**顶栏快捷栏**：标签栏右侧那一行扩展成 `搜索 / 通知 / 头像 / 快捷导航`，
复用原有 42px 行高、不额外占空间、不受 `hideTopBar` 收起影响。

| 形态 | 快捷栏内容 |
|---|---|
| 底栏 + 竖屏 | 搜索 + 快捷导航（大顶栏已有通知与头像，不重复） |
| 底栏 + 横屏 | 搜索 + 通知 + 头像 + 快捷导航（补齐横屏缺的入口） |
| 侧边栏模式 | 只留快捷导航（侧栏自带搜索 / 通知 / 头像） |

**头像直接跳个人档案**：`userAvatar` 默认 `onTap` 改为
`openMemberProfile()` —— 登录跳 `/member?mid=自己`，未登录去 `/loginPage`，
不再只是切到「我的」tab。侧栏头像同样生效。

**图中 7 项搬出「关于」**，全部进顶栏「快捷导航」bottom sheet，
行为一字不差：赞助开发者 / 导入导出搜寻记录 / Shorts 模式 /
投稿到 B 站 / 自定义规则源 / 中英文字体 / 恢复推荐设置。
关于页只留一条「快捷导航」跳转，不再重复列。

**内置 Kazumi**：新增 `lib/utils/rules/kazumi_builtin.dart`，直连
`Predidit/KazumiRules`（Kazumi 官方规则托管仓库，MIT）。首次打开
「自定义规则源」且本地无规则时自动同步一次，也可手动刷新；索引兼容
数组 / `{rules,data,list,items}` / `{name: file.json}` 三种结构，
主地址 + gh 镜像 + 备用索引名逐个尝试。同步来的规则与手工导入共用
`RuleRepo`，按 `name` 去重合并。`AnimeRule.apiLevel` 提到 5，官方
api 2~5 的规则不再被判成「需要更新客户端」。

> 内置的是**官方规则仓库的同步通道**，与 Kazumi 客户端自己的
> 「规则仓库」页面同一数据源；安装包里不写死任何站点规则，
> 清单由仓库动态返回，用户仍可随时手工导入 / 清空。

版本按「超大改动」从 `0.1.2.7-beta` 跳到 **`0.2.0-beta`**；
平台 versionCode 继续递增到 `0.2.0+12`，避免覆盖安装被判降级。

---

## 0.1.2.7-beta：底栏模式补回常驻搜索键

搜索图标原本只在 `userAndSearchVertical()` 里 —— 也就是**侧边栏**才有。
0.1.2.4 起横屏也走底栏、侧栏不再渲染，而首页 `customAppBar()` 又绑着
`MediaQuery.sizeOf(context).isPortrait`（横屏不显示），再加上 `hideTopBar`
默认开启、竖屏滚动后大搜索框会收起 —— 于是改成底栏后搜索入口整个消失。

现在标签栏**右侧**加一个 36px 常驻紧凑放大镜：

| 形态 | 搜索入口 |
|---|---|
| 悬浮胶囊底栏 / 满宽底栏、竖屏 | 顶部大搜索框 + 标签栏右侧常驻放大镜（滚动收起顶栏后仍可点） |
| 底栏、横屏 / 宽屏 | 只有常驻放大镜，不再加 44px 大搜索框，**不额外占高度** |
| 侧边栏模式 | 侧栏自带的放大镜，标签栏右侧不重复显示 |

用 `Obx` 订阅 `navLayoutTick`，切换导航形态立即跟着变；`_openSearch()`
统一复用原有 `hintText` 默认热搜词逻辑。`customAppBar()` 条件保持原样，
竖屏观感不变。只改 `lib/pages/home/view.dart` 一个文件，底层零改动。

---

## 0.1.2.6-beta：两种底栏形态都给内容腾出空间

`MainLayout` 原本把底栏直接**叠**在 body 之上、body 高度仍是满屏，
加上 `padding = _padding.copyWith(bottom: 0)` 连底部安全区都没留 ——
于是列表最后一行、卡片底部会被胶囊或满宽底栏盖住。

这版不猜常量，用 **layout 阶段实测的 `bottomNavSize.height`** 收缩 body：

| 形态 | 避让 | 额外间隙 |
|---|---|---|
| 悬浮胶囊底栏（开） | 完整避让实测高度 | **+10px** 呼吸空间；胶囊 `bottomPadding` 8 → 12，离屏幕底边也腾出一点 |
| 满宽底栏（关，MD3 / BottomNavigationBar） | 完整避让实测高度 | 0，等同标准 Scaffold |
| 单 tab 无底栏 | 不避让 | 恢复保留 `viewPadding.bottom` |

`MainLayout` 新增 `reserveForBottomNav` / `bottomNavGap`，
`updateRenderObject` 用 `covariant _RenderMainLayout` 同步字段（父类参数
是 slotted mixin 类型而非 `RenderObject`），侧边栏路径行为完全不变。

**两个开关改成即时生效**（之前是 `final` 缓存 + `needReboot: true`）：
`MainController.enableMYBar` / `floatingNavBar` 改为读 `Pref` 的 getter，
设置项 `onChanged` 触发已有的 `navLayoutTick`，主框架 `Obx` 立即重建。
切「悬浮底栏」开 / 关不用重启。

底层 `lib/http/`、二维码、登录、播放器、弹幕、Shorts 评论一律不动。

---

## 0.1.2.5-beta：Shorts 评论区加载不全 / 回复出不来

之前面板只请求一次 `ReplyHttp.replyList(page: 1)`，**没有分页**：
未登录走 `/x/v2/reply/wbi/main`，首屏只回少量根评论加
`pagination_reply.next_offset`，不翻游标就永远只有几条；登录走旧
`/x/v2/reply`，`pn` 不递增也停在首页。楼中楼则**完全没实现** ——
`ReplyItemModel.replies` / `rcount` 没渲染，也没调 `replyReplyList`。

这版重写面板（`lib/pages/shorts/comments.dart` 一个文件）：

| 能力 | 做法 |
|---|---|
| 根评论全量 | 登录 `pn` 递增、未登录用 `next_offset` 游标；首屏连续补足 ≥20 条，滚到底自动续，另有「加载更多」按钮 |
| 接口降级 | 旧接口只回几条但总数很大时，自动切到 `/main` 游标接口重拉 |
| 置顶 / 去重 | `topReplies` 首页合并一次、按 `rpid` 去重，标题显示 `cursor.all_count` |
| 楼中楼预览 | 主评论自带 `replies` 先本地渲染 3 条，不用等网络 |
| 全部回复 | 点「查看全部 N 条回复」用 `ReplyHttp.replyReplyList` 分页拉（`page.count` 判结束），自动续页 |
| 楼中楼回复 | 点某条回复设为 @对象，`replyAdd` 正确带 `root` / `parent`，发完局部刷新 |
| 排序 | 热度 / 时间一键切换，立即重拉 |

`lib/http/`、WBI、buvid、bili_ticket、dm_img、二维码、登录、Hive、
播放器、弹幕、下载数据层**一行未动**。构造参数不变，`item.dart` 不用改。

---

## 0.1.2.4-beta：横屏 / 平板也用图3那种胶囊底栏

竖屏（个人页）是居中悬浮胶囊底栏，一横屏就自动变成左侧边栏 ——
根因在 `MainApp.didChangeDependencies` 的 `size.isPortrait` 判断，
它把出厂预设 `useSideBar=false` + `floatingNavBar=true` 覆盖掉了。

**设置 → 外观 → 横屏也用底部导航栏**（预设开启）：

| 开关 | 横屏 / 宽屏 | 竖屏 |
|---|---|---|
| 开启（预设） | 图3 那种居中悬浮胶囊底栏 | 同左 |
| 关闭 | 回到上游自动判断（左侧边栏） | 底栏 |

优先级：手动开启「改用侧边栏」> 本开关 > 上游方向 / 宽度判断。

**即时生效不用重启**：`MainController.navLayoutTick` 作为信号，
`MainApp.build` 用 `Obx` 订阅，改完开关 `tick++` 立即重算
`useBottomNav` 并重建主框架；旋转屏幕时 `MediaQuery` 变化也会重算。

底栏本体仍是原来的 `FloatingNavigationBar`（4 项：首页 / 动态 /
Shorts / 我的），没有换控件，所以图3的观感、选中胶囊、角标都保留。
三层竖屏白名单、抖音式互动、二级页面侧滑返回一律不动。

---

## 0.1.2.3-beta：恢复二级页面侧滑返回

0.1.0 基线的 `pageTransitionsTheme` **只配置了 Android**，没有覆盖
iOS / macOS —— `PageTransitionsTheme` 的默认 builder 在这两个平台就是
Cupertino 转场，自带边缘侧滑手势。0.1.0.1-beta 为了满足「预设 Cupertino
但不要侧滑」，把 iOS / macOS 显式覆盖成了 `ZoomPageTransitionsBuilder`，
Zoom 不带手势检测器，结果**所有**二级页面都滑不动了。

这版的正确修法是**不覆盖默认值**：

| 开关 | builders 里 iOS/macOS | 效果 |
|---|---|---|
| 开启（预设） | 不写 | 默认 Cupertino 转场，左边缘右滑可关闭二级页面 |
| 关闭 | `ZoomPageTransitionsBuilder` | 回到以前的无手势模式 |

`GetX` 保持 `Transition.native`，它会走
`Theme.of(context).pageTransitionsTheme`，正是上面这条路径；改成
`Transition.cupertino` 反而会绕过默认 builder，所以没有动它。

**设置 → 外观 → 二级页面侧滑返回**：改完 `ThemeUtils.applyNow()`
立即重建主题，**即时生效不用重启**（已入栈页面保持原动画，新打开的
二级页面立即生效）。Hive key 直接用字符串字面量，不新增常量。

回复页侧滑关闭（`slideDismissReplyPage`）仍按之前要求保持预设 `false`，
没有擅自打开。底部弹出的评论面板属于 BottomSheet，本来就不走页面侧滑。

---

## 0.1.2.2-beta：预设保留以前的模式

按反馈把「自动进入 Shorts」改成**设置里的可选项，预设关闭**：

| 选项 | 行为 |
|---|---|
| 保留以前的模式（**预设**） | 点竖屏视频照常打开普通详情页，和装 Shorts 之前完全一样 |
| 自动进入 Shorts | 点竖屏视频直接进 Shorts 上下滑 |

- 出厂推荐设置真源 `assets/settings/default_settings.json` 与
  `DefaultSettings` 的 Dart fallback 都显式写入
  `"autoShortsMode": false`；`ShortsGate.autoEnabled` 缺省同样返回 `false`
- 用户手动改过的值优先，不会被出厂设置覆盖；改完即时生效，不用重启
- 设置面板里直接标出「当前：保留以前的模式（预设）」／「当前：自动进入 Shorts」
- 空态、加载态也加了「Shorts 设置」入口 —— 预设关着的时候，
  从侧边栏进 Shorts 一样找得到开关
- 侧边栏 / 低栏的 `Shorts` 入口不变；想刷竖屏随时手动进

三层白名单、抖音式互动、导航配置全部不动。

---

## 0.1.2.1-beta：Shorts 补齐抖音基本功能

上一版只有「能播 + 上下滑 + 三层竖屏闸」，互动基本是空的，这版补齐闭环：

| 功能 | 实现 |
|---|---|
| 单击暂停 / 播放 | 手势层 + 中央图标反馈 |
| 双击点赞 | 点击位置的爱心动画，并调用真实点赞接口 |
| 循环播放 | 播完 `seek(0)` 自动重播（1 秒节流防抖） |
| 可拖拽进度条 | 点按 / 横拖 seek，按服务端 duration 计算 |
| 长按 2 倍速 | `player.setRate(2.0)`，松手回 1.0 |
| 静音 | `player.setVolume(0/100)` |
| 点赞 / 收藏 / 关注 | `VideoHttp.likeVideo` / `FavHttp.favVideo` / `VideoHttp.relationMod`，默认收藏夹全局缓存一次；未登录只提示不请求 |
| 评论 | 底部半屏面板拉评论 + 发评论，发完刷新列表 |
| 分享 | 复制链接 / 系统分享 / 打开详情页 |
| 作者与数据 | 头像、@昵称、描述、真实点赞/收藏/评论/分享/播放数 |

顺带修上一版如实说过的问题：dash 回退原先只取视频轨、可能没声音，
现在用项目 `pl_player` 已验证的 `edl://` 把视频轨与音频轨合并。

**三层白名单（不刷横屏）一个字没松**：入口明确竖屏才切、列表逐条
服务端 `dimension` 确认、libmpv 运行时尺寸再判一次。

---

## 0.1.2-beta：Shorts 模式

**竖屏视频可自动切到 Shorts**（0.1.2.2-beta 起预设关闭，见下）；主导航（低栏 / 侧边栏 / 抽屉）新增
`Shorts` 入口；**保证不会刷到横屏**。

### 三层白名单（不是概率过滤）

| 层 | 位置 | 规则 |
|---|---|---|
| ① 入口 | `PageUtils.toVideoPage` | 只有 `Dimension.isVertical` 或 `isVerticalFromUri` **明确**判定竖屏才自动切；未知尺寸继续走普通详情页 |
| ② 数据 | `ShortsController` + `ShortsGate.confirm` | 列表里每一条都向 `/x/web-interface/wbi/view` 要一次权威 `dimension`，`height > width` 才入列；横屏 / 缺尺寸 / 接口失败 / 非 `av` 卡片全部丢弃 |
| ③ 渲染 | `ShortsItem._checkRuntime` | 播放器给出 libmpv `dw/dh` 真实显示尺寸后，若 `w > h * 1.15` 立刻踢出列表并自动滑下一条 |

没有「先加进去再说」的路径：任何一条进 Shorts 流的视频都要先被明确证明是竖屏。

### 其它

- 竖向 `PageView` 上下滑，只有当前页播放，切走即释放 Player
- 播放地址优先 `/x/tv/playurl` 的 `durl`（带音频的 mp4 直链），回退 wbi/playurl 的 dash 视频轨
- 顶部「设置」里可开启／关闭「竖屏自动进入 Shorts」，**即时生效**（0.1.2.2-beta 起预设为关）
- 右侧操作：详情页 / 复制链接 / 换一批；支持下拉刷新重新筛

`NavigationBarType` 末尾追加 `shorts`，`MainController.setNavBarConfig` 会把
新项补进已保存的排序配置，所以老用户也能看到入口。

---

## 0.1.1-beta 新增

### 客户端投稿到 B 站

`关于 → 投稿到 B 站`：选本机影片 → 标题／分区／简介／标签／版权 →
分片上传 → 提交创作中心。流程是官方 Web 投稿的
`preupload → uploads 初始化 → 分片 PUT → parts 合并 → add/v3`，
只使用**当前登录账号自己的 Cookie 与 csrf**，独立 Dio 实例，
不复用项目的 B 站请求拦截器。进度实时显示，完成后复制链接。
仍需在 B 站完成审核。

### 多源规则执行引擎（真正跑起来）

上一版只有规则管理页，这一版把 Kazumi 兼容规则**执行**了：

| 文件 | 作用 |
|---|---|
| `lib/utils/rules/rule_model.dart` | Kazumi 全部字段（含 `muliSources` 等上游拼写） |
| `lib/utils/rules/xpath_mini.dart` | 受限 XPath：`//tag` / `/tag` / `tag[n]` / `tag[@attr]` / `text()` / `@href` |
| `lib/utils/rules/jsonpath_mini.dart` | 受限 JSONPath：`$.data.list[*].title`，禁 `..` 与过滤表达式 |
| `lib/utils/rules/rule_http.dart` | 独立 Dio、UA / Referer / `@keyword` / `usePost` / 相对链接补齐 |
| `lib/utils/rules/rule_engine.dart` | `search()` 并发多源、`chapters()` 线路与剧集 |
| `lib/utils/rules/rule_repo.dart` | Hive 读写，改完即时生效 |

`关于 → 自定义规则源 → 搜索测试` 输入关键词，所有已导入规则并发跑，
结果按来源展示；点进去解析选集，再交给内置 WebView / 系统播放器
（Kazumi 同样是「规则只带到播放页，视频嗅探由客户端负责」）。

**不预置任何站点规则**，全部由用户从剪贴板 / JSON / `kazumi://` 导入，
和 Kazumi 官方一致。规则请求用独立 Dio，绝不把 B 站登录态发给规则站点。

---

## 这一版做了什么

| 项 | 状态 |
|---|---|
| 回退 0.1.0 基线 | 代码内容整体回到 `31b5fee058`，0.2.x（原生 SwiftUI / 液态玻璃 / 白屏修复）全部丢弃 |
| 移除 SwiftUI 观感 | `SwiftUIStyle` 不再套用，文件与开关删除 |
| 移除外链兼容 | `LinkCardPage` 与兼容开关删除，外链直接走系统浏览器，失败复制链接 |
| 主题粉 | `customColor = 4294921369`（#FB7299），预设与默认值一致 |
| 低栏 | `useSideBar=false` / `mainTabBarView=true` / `floatingNavBar=true` |
| Cupertino 但禁侧滑 | iOS/macOS 页面转场改 `ZoomPageTransitionsBuilder`（无手势返回），`slideDismissReplyPage=false` |
| 预设可自行修改 | 真源是 `assets/settings/default_settings.json`，改 JSON 即改出厂值，不用碰 Dart |
| 设置即时生效 | 主题改完 `ThemeUtils.applyNow()`、过滤改完 `RecommendFilter.reload()`，全部去掉「重启后生效」 |
| 推荐流 | 新增 `RcmdQuality`：去重 / 剔直播广告位 / 复用上游过滤 / 同 UP 连刷最多 2 条 |
| 搜寻记录汇出汇入 | `SearchHistoryArchive`，单独导出 `historyWord` box（设置导出不含它） |
| 自定义规则源 | Kazumi 规则 JSON 兼容，支持单条 / 数组 / `kazumi://` 导入；**不预置任何站点**，规则全由用户自己导入 |

### 预设说明

以用户导出的 `piliplay_setting_piliplus_pad_20261129105059.json` 为基础，
去掉设备/个人相关项（`buvid`、`blockUserID`、`customAppFont`、
`customAppFontNames`、`appFont`）—— 这些是本机路径与设备指纹，
作为出厂预设会让所有用户串号或路径失效。其余键值原样保留。
`swiftUIStyle` 因功能移除而删掉；`slideDismissReplyPage` 按禁侧滑要求设为 false。

### 自定义规则源

和 Kazumi 官方一致：**不内置任何站点规则**。规则由用户从剪贴板 / JSON 导入，
字段兼容 `api / name / version / baseURL / searchURL / searchList /
searchName / searchResult / chapterRoads / chapterResult / referer /
userAgent / usePost / searchMode / chapterMode` 等。
本版提供规则管理、必填校验、导入导出框架；HTTP + XPath/JSONPath 的
规则执行引擎未内置，页面里如实标注。

### 接口与登录

`lib/http/`、WBI、buvid 激活、bili_ticket、dm_img、二维码、扫码轮询、
Cookie 合并、凭据存储、Hive、播放器、弹幕、下载数据层**全部保持 0.1.0 原样**。

---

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

## 主题色

统一为 **粉色 `#FB7299`**：

- Flutter：`colorThemeTypes[1]`，`Pref.customColor` 默认值与出厂预设均为 `1`
- iOS：同一套 Flutter 主题下 `SwiftUIStyle` 沿用品牌粉强调色
- Android：图标前景 `#FFFB7299`，应用内保持原有 Material 观感

## 不提供的能力

破解 / 绕过大会员画质、付费内容、鉴权或计费的脚本与实现，一律不提供。
项目永久免费、无广告、非盈利。

