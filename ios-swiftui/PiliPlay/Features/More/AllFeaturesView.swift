import SwiftUI

/// 功能总览：把全量能力串成一张可直接点的矩阵，避免入口藏太深。
struct AllFeaturesView: View {
    private struct Entry: Identifiable {
        let id = UUID()
        let title: String
        let icon: String
        let note: String
        let destination: AnyView
    }

    private var entries: [Entry] {
        [
            Entry(title: "首页推荐 / 热门", icon: "house.fill", note: "推荐流、热门分页、大家都在搜",
                  destination: AnyView(HomeView())),
            Entry(title: "动态", icon: "windmill", note: "关注 UP 的视频动态",
                  destination: AnyView(DynamicView())),
            Entry(title: "历史记录", icon: "clock.arrow.circlepath", note: "观看历史",
                  destination: AnyView(HistoryView())),
            Entry(title: "搜索", icon: "magnifyingglass", note: "热搜 / 联想 / 排序 / 时长",
                  destination: AnyView(SearchView())),
            Entry(title: "排行榜", icon: "chart.bar.fill", note: "全站与 16 个分区",
                  destination: AnyView(RankingView())),
            Entry(title: "直播", icon: "dot.radiowaves.left.and.right", note: "分区列表与直播间",
                  destination: AnyView(LiveView())),
            Entry(title: "番剧 / 国创", icon: "film.stack", note: "季度与分集",
                  destination: AnyView(PgcView())),
            Entry(title: "下载到本机", icon: "arrow.down.to.line", note: "SnapAny → 设备 MP4",
                  destination: AnyView(DeviceDownloadView())),
            Entry(title: "离线缓存", icon: "internaldrive", note: "分P批量 / 断点 / 字幕弹幕",
                  destination: AnyView(OfflineCacheView())),
            Entry(title: "弹幕屏蔽", icon: "text.bubble", note: "关键词 / 正则 / 用户 / 类型",
                  destination: AnyView(DanmakuFilterView())),
            Entry(title: "推荐过滤", icon: "line.3.horizontal.decrease", note: "屏蔽词 / UP / 时长",
                  destination: AnyView(RecommendFilterView())),
            Entry(title: "中英文字体", icon: "textformat", note: "中文一套、英文一套",
                  destination: AnyView(TypographySettingsView())),
            Entry(title: "双语字幕", icon: "captions.bubble", note: "中英双轨 / 字号 / 描边",
                  destination: AnyView(SubtitleSettingsView())),
            Entry(title: "外部链接兼容", icon: "link", note: "容器里链接必定可见可复制",
                  destination: AnyView(LinkSettingsView())),
            Entry(title: "推荐设置", icon: "slider.horizontal.3", note: "只补缺失 / 强制恢复",
                  destination: AnyView(PresetView())),
            Entry(title: "设置", icon: "gearshape", note: "主题 / 布局 / 播放 / 存储",
                  destination: AnyView(SettingsView())),
            Entry(title: "赞助开发者", icon: "heart.fill", note: "AlipayHK",
                  destination: AnyView(SponsorView())),
        ]
    }

    var body: some View {
        List(entries) { entry in
            NavigationLink {
                entry.destination
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: entry.icon)
                        .font(.system(size: 17))
                        .foregroundStyle(Theme.pink)
                        .frame(width: 26)
                    VStack(alignment: .leading, spacing: 3) {
                        PiliPlayText(text: entry.title, size: 15, weight: .medium)
                        Text(entry.note).font(.caption).foregroundStyle(Theme.textDim)
                    }
                }
                .padding(.vertical, 3)
            }
        }
        .navigationTitle("全部功能")
    }
}
