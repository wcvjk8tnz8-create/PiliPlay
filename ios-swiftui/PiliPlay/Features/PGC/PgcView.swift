import SwiftUI

/// 番剧 / 国创：季度列表 + 分集网格，点集走统一视频详情播放。
struct PgcView: View {
    @State private var seasons: [PgcSeasonInfo] = []
    @State private var loading = false

    var body: some View {
        Group {
            if loading && seasons.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if seasons.isEmpty {
                VStack(spacing: 12) {
                    Text("暂无番剧数据").foregroundStyle(Theme.textDim)
                    Button("重试") { Task { await load() } }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(seasons) { season in
                    NavigationLink {
                        PgcSeasonView(season: season)
                    } label: {
                        HStack(spacing: 12) {
                            RemoteImage(url: season.cover) {
                                Rectangle().fill(Color.gray.opacity(0.12))
                            }
                            .aspectRatio(3 / 4, contentMode: .fill)
                            .frame(width: 68)
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                            VStack(alignment: .leading, spacing: 6) {
                                PiliPlayText(text: season.title, size: 15, weight: .semibold)
                                Text("\(season.episodes.count) 集")
                                    .font(.caption)
                                    .foregroundStyle(Theme.textDim)
                                Text(season.desc)
                                    .font(.caption2)
                                    .foregroundStyle(Theme.textFaint)
                                    .lineLimit(2)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("番剧")
        .refreshable { await load() }
        .task { await load() }
    }

    private func load() async {
        guard !loading else { return }
        loading = true
        defer { loading = false }
        seasons = await BiliService.pgcPopularSeasons()
    }
}

struct PgcSeasonView: View {
    let season: PgcSeasonInfo

    private let columns = [GridItem(.adaptive(minimum: 110), spacing: 12)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                PiliPlayText(text: season.title, size: 18, weight: .bold)
                if !season.desc.isEmpty {
                    Text(season.desc).font(.caption).foregroundStyle(Theme.textDim)
                }
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(season.episodes) { ep in
                        NavigationLink {
                            VideoDetailView(bvid: ep.bvid)
                        } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                RemoteImage(url: ep.cover) {
                                    Rectangle().fill(Color.gray.opacity(0.12))
                                }
                                .aspectRatio(16 / 9, contentMode: .fill)
                                .clipShape(RoundedRectangle(cornerRadius: 7))
                                Text("\(ep.title) \(ep.longTitle)")
                                    .font(.caption)
                                    .lineLimit(2)
                                Text(Format.duration(ep.duration))
                                    .font(.caption2)
                                    .foregroundStyle(Theme.textFaint)
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
            .padding()
        }
        .navigationTitle(season.title)
    }
}
