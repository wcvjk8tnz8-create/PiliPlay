import SwiftUI

/// 应用根视图 —— 布局参考用户截图：
///   · 形态一：左侧固定侧边栏 + 五个导航项（选中态玻璃胶囊）
///   · 形态二：屏幕顶部居中的胶囊标签栏
///   · 左上角 / 胶囊左侧的按钮在两种形态间切换
///   · 未登录时主区域为「登录后使用此功能」空状态
///   · **不使用截图里的彩色渐变背景**，底色为纯深色
///
/// 功能按当前 Flutter 版对齐：首页 / 动态 / 历史记录 / 我的 / 搜索，
/// 另有排行榜、视频详情与播放、弹幕、评论、三连、扫码登录、设置、赞助、
/// 下载到本机。Core（接口 / WBI / 二维码 / 登录）保持原样。
struct RootView: View {
    @EnvironmentObject private var credentials: CredentialStore
    @AppStorage("piliplay.navLayout") private var layoutRaw = NavLayout.sidebar.rawValue
    @State private var tab: AppTab = .home
    @State private var showLogin = false

    private var layoutValue: NavLayout {
        NavLayout(rawValue: layoutRaw) ?? .sidebar
    }

    private var layoutBinding: Binding<NavLayout> {
        Binding<NavLayout>(
            get: { NavLayout(rawValue: layoutRaw) ?? .sidebar },
            set: { layoutRaw = $0.rawValue }
        )
    }

    var body: some View {
        Group {
            if layoutValue == .sidebar {
                sidebarBody
            } else {
                capsuleBody
            }
        }
        .background(Theme.bg.ignoresSafeArea())
        .ppGlobalTypography()
        .onAppear { PresetStore.shared.applyMissingKeys() }
        .sheet(isPresented: $showLogin) {
            LoginView().environmentObject(credentials)
        }
    }

    // MARK: 形态一：NavigationSplitView 侧边栏
    private var sidebarBody: some View {
        NavigationSplitView {
            GlassSidebar(tab: $tab, layout: layoutBinding)
                .navigationSplitViewColumnWidth(min: 260, ideal: 290, max: 330)
        } detail: {
            NavigationStack { content }
        }
    }

    // MARK: 形态二：顶部胶囊标签栏
    private var capsuleBody: some View {
        VStack(spacing: 0) {
            HStack {
                Spacer(minLength: 0)
                GlassTabBar(tab: $tab, layout: layoutBinding)
                Spacer(minLength: 0)
            }
            .padding(.top, 10)
            .padding(.horizontal, 12)
            NavigationStack { content }
        }
    }

    @ViewBuilder
    private var content: some View {
        if !credentials.isLogin && (tab == .home || tab == .dynamic || tab == .history) {
            EmptyStateView { showLogin = true }
        } else {
            switch tab {
            case .home:
                HomeView()
            case .dynamic:
                DynamicView()
            case .history:
                HistoryView()
            case .mine:
                MineView()
            case .search:
                SearchView()
            }
        }
    }
}
