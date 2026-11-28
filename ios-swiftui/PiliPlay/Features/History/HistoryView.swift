import SwiftUI

/// 历史记录 tab —— 对齐 Flutter 版「历史记录」页。
struct HistoryView: View {
    @EnvironmentObject private var credentials: CredentialStore
    @State private var items: [VideoItem] = []
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        Group {
            if !credentials.isLogin {
                EmptyStateViewWithLogin()
            } else if loading && items.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error, items.isEmpty {
                VStack(spacing: 12) {
                    Text(error).font(.subheadline).foregroundStyle(Theme.textDim)
                    Button("重试") { Task { await load() } }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if items.isEmpty {
                Text("暂无观看历史").foregroundStyle(Theme.textDim)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(items) { item in
                    VideoRow(item: item)
                        .padding(.vertical, 4)
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("历史记录")
        .refreshable { await load() }
        .task { await load() }
    }

    private func load() async {
        guard !loading else { return }
        loading = true
        error = nil
        defer { loading = false }
        do {
            items = try await BiliService.history()
        } catch {
            self.error = error.localizedDescription
        }
    }
}
