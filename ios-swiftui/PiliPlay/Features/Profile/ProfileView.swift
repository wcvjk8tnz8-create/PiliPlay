import SwiftUI
import Foundation

/// 我的 tab —— 对齐 Flutter 版「我的」页（个人中心 + 内容入口 + 应用入口）。
struct MineView: View {
    @EnvironmentObject private var credentials: CredentialStore
    @State private var myInfo: MyInfo?
    @State private var showLogin = false
    @State private var showLogout = false

    var body: some View {
        List {
            Section {
                profileHeader
            }

            Section("内容") {
                NavigationLink("全部功能") { AllFeaturesView() }
                NavigationLink("观看历史") { HistoryView() }
                NavigationLink("我的收藏夹") { FavListView() }
                NavigationLink("稍后再看") { WatchLaterView() }
                NavigationLink("排行榜") { RankingView() }
                NavigationLink("直播") { LiveView() }
                NavigationLink("番剧 / 国创") { PgcView() }
                NavigationLink("下载到本机") { DeviceDownloadView() }
                NavigationLink("离线缓存") { OfflineCacheView() }
            }

            Section("偏好") {
                NavigationLink("弹幕屏蔽") { DanmakuFilterView() }
                NavigationLink("推荐过滤") { RecommendFilterView() }
                NavigationLink("中英文字体") { TypographySettingsView() }
                NavigationLink("双语字幕") { SubtitleSettingsView() }
                NavigationLink("外部链接兼容") { LinkSettingsView() }
                NavigationLink("推荐设置") { PresetView() }
            }

            Section("应用") {
                NavigationLink("设置") { SettingsView() }
                NavigationLink("赞助开发者") { SponsorView() }
                NavigationLink("关于") { AboutCardView() }
            }

            if credentials.isLogin {
                Section {
                    Button("退出登录", role: .destructive) { showLogout = true }
                }
            }
        }
        .navigationTitle("我的")
        .sheet(isPresented: $showLogin) {
            LoginView().environmentObject(credentials)
        }
        .confirmationDialog("退出登录？", isPresented: $showLogout) {
            Button("退出登录", role: .destructive) {
                CredentialStore.shared.logout()
            }
            Button("取消", role: .cancel) {}
        }
        .task { await load() }
    }

    @ViewBuilder
    private var profileHeader: some View {
        if credentials.isLogin {
            HStack(spacing: 14) {
                RemoteImage(url: avatarURL) {
                    Circle().fill(Theme.pink.opacity(0.18))
                }
                .frame(width: 56, height: 56)
                .clipShape(Circle())
                VStack(alignment: .leading, spacing: 4) {
                    Text(displayName)
                        .font(.headline)
                    Text(levelText)
                        .font(.caption)
                        .foregroundStyle(Theme.textDim)
                }
            }
            .padding(.vertical, 4)
        } else {
            VStack(spacing: 10) {
                Image(systemName: "person.crop.circle")
                    .font(.system(size: 44))
                    .foregroundStyle(Theme.textDim)
                Text("未登录")
                    .font(.headline)
                Button("登录 B 站") { showLogin = true }
                    .buttonStyle(.borderedProminent)
                    .tint(Theme.pink)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 8)
        }
    }

    /// 个人资料文案：先解开 MyInfo，避免 Loose 类型的双层 Optional 陷阱
    private var displayName: String {
        if let info = myInfo, let name = info.name,
           let value = name.value, !value.isEmpty { return value }
        return credentials.credential.uname
    }

    private var levelText: String {
        guard let info = myInfo else { return "Lv0 · 硬币 0" }
        return "Lv\(info.level.int) · 硬币 \(info.coins.int)"
    }

    /// 头像：先解开 MyInfo，再取 LooseString.value（避免双层 Optional 反模式）
    private var avatarURL: URL? {
        guard let info = myInfo, let face = info.face else { return nil }
        return CDN.normalize(face.value)
    }

    private func load() async {
        guard credentials.isLogin else { return }
        myInfo = try? await BiliService.myInfo()
    }
}

/// 收藏夹列表（Core 的 BiliService.favFolders 已实现）
struct FavListView: View {
    @State private var folders: [FavFolder] = []
    @State private var loading = false

    var body: some View {
        Group {
            if loading && folders.isEmpty {
                ProgressView()
            } else if folders.isEmpty {
                Text("暂无收藏夹").foregroundStyle(Theme.textDim)
            } else {
                List(Array(folders.enumerated()), id: \.offset) { _, folder in
                    VStack(alignment: .leading, spacing: 4) {
                        Text(folder.title.string)
                            .font(.subheadline)
                        Text("\(folder.mediaCount.int) 个内容")
                            .font(.caption)
                            .foregroundStyle(Theme.textDim)
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle("我的收藏夹")
        .task {
            loading = true
            folders = (try? await BiliService.favFolders()) ?? []
            loading = false
        }
    }
}

struct OfflineCacheNoteView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                Text("两种「保存」方式")
                    .font(.title3.bold())
                Text("• 下载到本机：通过 SnapAny 把视频存成设备里的 MP4，"
                     + "可在「文件」App / 分享菜单里找到，不依赖本 App。")
                Text("• 离线缓存：应用内缓存（分P批量、断点、字幕与弹幕一起存），"
                     + "目前完整实现仍在 Flutter 版，SwiftUI 版只保留入口说明。")
                Text("SwiftUI 版不伪造登录态、不绕过会员鉴权；清晰度以解析服务"
                     + "按链接实际返回为准。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }
            .padding()
        }
        .navigationTitle("离线缓存说明")
    }
}

struct AboutCardView: View {
    var body: some View {
        List {
            Section {
                LabeledContent("应用", value: Theme.appName)
                LabeledContent("前端", value: "原生 SwiftUI（Liquid Glass 观感）")
                LabeledContent("版本",
                    value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "-")
                LabeledContent("主题色", value: "#FB7299")
            }
            Section {
                Text("无广告、不追踪、非盈利的第三方哔哩哔哩客户端。"
                     + "与哔哩哔哩官方无任何关联。")
                    .font(.subheadline)
                    .foregroundStyle(Theme.textDim)
            }
        }
        .navigationTitle("关于")
    }
}


/// 稍后再看
struct WatchLaterView: View {
    @State private var items: [VideoItem] = []
    @State private var loading = false

    var body: some View {
        Group {
            if loading && items.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if items.isEmpty {
                Text("稍后再看是空的")
                    .foregroundStyle(Theme.textDim)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(items) { item in
                    VideoRow(item: item).padding(.vertical, 4)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("稍后再看")
        .refreshable { await load() }
        .task { await load() }
    }

    private func load() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        items = await BiliService.watchLater()
    }
}
