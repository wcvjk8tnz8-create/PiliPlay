import SwiftUI

/// 出厂预设：查看全部推荐项、只补缺失键、强制恢复。
struct PresetView: View {
    @State private var items: [PresetItem] = PresetStore.shared.items()
    @State private var message: String?

    var body: some View {
        List {
            Section("操作") {
                Button {
                    PresetStore.shared.applyMissingKeys()
                    message = "已补齐缺失项，你改过的值没有被覆盖"
                } label: {
                    Label("只补齐缺失设置", systemImage: "plus.circle")
                }
                Button {
                    PresetStore.shared.restoreAll()
                    message = "已恢复 PiliPlay 推荐设置"
                } label: {
                    Label("恢复全部推荐设置", systemImage: "arrow.counterclockwise")
                }
                Text("新装即生效；只补不覆盖。个人数据（buvid、屏蔽用户 ID、"
                     + "快捷收藏夹）刻意不进预设，避免串号与风控。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
                if let message {
                    Text(message).font(.caption).foregroundStyle(Theme.pink)
                }
            }

            Section("推荐项（\(items.count)）") {
                ForEach(items) { item in
                    VStack(alignment: .leading, spacing: 3) {
                        Text(item.id).font(.caption.monospaced())
                        Text("\(String(describing: item.value)) · \(item.note)")
                            .font(.caption2)
                            .foregroundStyle(Theme.textDim)
                    }
                }
            }
        }
        .navigationTitle("推荐设置")
    }
}
