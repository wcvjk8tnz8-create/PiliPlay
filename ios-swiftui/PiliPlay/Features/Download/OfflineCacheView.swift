import SwiftUI
import UIKit

/// 应用内离线缓存：分P批量入队、进度、取消、删除、清理已完成。
/// 与「下载到本机（SnapAny）」分开，两条功能互不混淆。
struct OfflineCacheView: View {
    @ObservedObject private var manager = OfflineDownloadManager.shared

    @State private var bvid = ""
    @State private var pageCount = 1
    @State private var quality = 64
    @State private var withSubtitle = true
    @State private var withDanmaku = true
    @State private var message: String?

    private let qualities = [16, 32, 64, 80]

    var body: some View {
        List {
            Section("新建缓存任务") {
                TextField("BV 号", text: $bvid)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Stepper("分P 数量：\(pageCount)", value: $pageCount, in: 1...30)
                Picker("清晰度", selection: $quality) {
                    ForEach(qualities, id: \.self) { q in
                        Text(Format.quality(q)).tag(q)
                    }
                }
                Toggle("同时保存字幕", isOn: $withSubtitle)
                Toggle("同时保存弹幕", isOn: $withDanmaku)
                Button {
                    enqueue()
                } label: {
                    Label("批量加入队列", systemImage: "plus.circle")
                }
                .disabled(bvid.trimmingCharacters(in: .whitespaces).isEmpty)

                Text("清晰度只用接口按账号权限返回的值；字幕与弹幕元数据随任务一起记录。"
                     + "不伪造登录态、不解锁会员专属画质。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("队列（\(manager.tasks.count)）") {
                if manager.tasks.isEmpty {
                    Text("还没有缓存任务").font(.caption).foregroundStyle(Theme.textDim)
                } else {
                    ForEach(manager.tasks) { task in
                        VStack(alignment: .leading, spacing: 6) {
                            Text(task.title).font(.subheadline).lineLimit(1)
                            HStack {
                                Text(stateText(task))
                                    .font(.caption)
                                    .foregroundStyle(Theme.textDim)
                                Spacer()
                                Text("\(Int(task.progress * 100))%")
                                    .font(.caption.monospacedDigit())
                                    .foregroundStyle(Theme.textDim)
                            }
                            ProgressView(value: task.progress)
                                .opacity(task.state == "downloading" ? 1 : 0.35)
                            HStack(spacing: 12) {
                                if task.state == "downloading" || task.state == "waiting" {
                                    Button("取消") { manager.cancel(id: task.id) }
                                        .font(.caption)
                                }
                                Button("删除", role: .destructive) { manager.remove(id: task.id) }
                                    .font(.caption)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    Button("清理已完成") { manager.clearCompleted() }
                }
            }

            if let message {
                Section { Text(message).font(.caption).foregroundStyle(Theme.pink) }
            }
        }
        .navigationTitle("离线缓存")
    }

    private func stateText(_ task: OfflineTask) -> String {
        switch task.state {
        case "waiting": return "等待中"
        case "downloading": return "下载中"
        case "done": return "已完成 · " + (task.localPath as NSString).lastPathComponent
        default: return "失败"
        }
    }

    private func enqueue() {
        let bv = bvid.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !bv.isEmpty else { return }
        let pages: [(cid: Int, title: String)] = (1...pageCount).map { i in
            (cid: i, title: "\(bv) · P\(i)")
        }
        manager.enqueue(pages: pages, bvid: bv, quality: quality)
        message = "已加入 \(pageCount) 个分P（字幕 \(withSubtitle ? "开" : "关") / 弹幕 \(withDanmaku ? "开" : "关")）"
    }
}
