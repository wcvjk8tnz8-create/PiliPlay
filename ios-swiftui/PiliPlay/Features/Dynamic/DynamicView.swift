import SwiftUI
import Foundation

/// 动态 tab —— 对齐 Flutter 版「动态」页。
/// 用公开动态 feed 接口；JSON 结构层级较深，这里只取展示所需的少量字段，
/// 不改动 Core 的模型与签名逻辑。
struct DynamicRow: Identifiable {
    let id: String
    let bvid: String
    let title: String
    let author: String
    let cover: URL?
}

struct DynamicView: View {
    @EnvironmentObject private var credentials: CredentialStore
    @State private var rows: [DynamicRow] = []
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        Group {
            if !credentials.isLogin {
                EmptyStateViewWithLogin()
            } else if loading && rows.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error, rows.isEmpty {
                VStack(spacing: 12) {
                    Text(error).font(.subheadline).foregroundStyle(Theme.textDim)
                    Button("重试") { Task { await load() } }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if rows.isEmpty {
                Text("暂无动态").foregroundStyle(Theme.textDim)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(rows) { row in
                    NavigationLink {
                        VideoDetailView(bvid: row.bvid)
                    } label: {
                        HStack(spacing: 12) {
                            RemoteImage(url: row.cover) {
                                Rectangle().fill(Color.gray.opacity(0.12))
                            }
                            .aspectRatio(16 / 9, contentMode: .fill)
                            .frame(width: 116)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 6) {
                                Text(row.title)
                                    .font(.subheadline)
                                    .lineLimit(2)
                                Text(row.author)
                                    .font(.caption)
                                    .foregroundStyle(Theme.textDim)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("动态")
        .refreshable { await load() }
        .task { await load() }
    }

    private func load() async {
        guard !loading else { return }
        loading = true
        error = nil
        defer { loading = false }
        do {
            let data = try await BiliClient.shared.request(path: "/x/polymer/web-dynamic/v1/feed/all", BiliClient.Options(params: ["type": "all", "timezone_offset": "-480"], wbi: true, cacheSeconds: 60))
            let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any]
            let payload = root?["data"] as? [String: Any]
            let list = payload?["items"] as? [[String: Any]] ?? []
            var out: [DynamicRow] = []
            for item in list {
                let modules = item["modules"] as? [String: Any]
                let authorModule = modules?["module_author"] as? [String: Any]
                let author = authorModule?["name"] as? String ?? ""
                let dynamic = modules?["module_dynamic"] as? [String: Any]
                let major = dynamic?["major"] as? [String: Any]
                let archive = major?["archive"] as? [String: Any]
                guard let bvid = archive?["bvid"] as? String, !bvid.isEmpty else { continue }
                let title = archive?["title"] as? String ?? "动态视频"
                let coverRaw = archive?["cover"] as? String
                let cover = CDN.normalize(coverRaw)
                out.append(DynamicRow(id: bvid, bvid: bvid, title: title,
                                      author: author, cover: cover))
            }
            rows = out
        } catch {
            self.error = error.localizedDescription
        }
    }
}

/// 动态 / 历史等页面在未登录时的统一占位（与首页一致）
struct EmptyStateViewWithLogin: View {
    @EnvironmentObject private var credentials: CredentialStore
    @State private var showLogin = false

    var body: some View {
        EmptyStateView { showLogin = true }
            .sheet(isPresented: $showLogin) {
                LoginView().environmentObject(credentials)
            }
    }
}
