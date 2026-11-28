import SwiftUI
import UIKit

/// 「下载到本机」页面：SnapAny 网页 / 官方 API + 已落盘文件管理。
/// 不是应用内离线缓存，文件直接成为设备里的 MP4。
struct DeviceDownloadView: View {
    let initialBVID: String

    init(bvid: String = "") {
        self.initialBVID = bvid
    }

    @State private var bvid: String = ""
    @State private var apiKey: String = SnapAnyService.shared.apiKey
    @State private var medias: [SnapAnyMedia] = []
    @State private var localFiles: [URL] = []
    @State private var busy = false
    @State private var message: String?
    @State private var shareURL: URL?

    private var link: String {
        SnapAnyService.biliLink(bvid: bvid.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    var body: some View {
        List {
            Section("视频链接") {
                TextField("BV 号，例如 BV1xx411c7mD", text: $bvid)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Text(link)
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
                    .lineLimit(2)
                Button {
                    UIPasteboard.general.string = link
                    message = "链接已复制，粘贴到 SnapAny 输入框即可"
                } label: {
                    Label("复制 B 站链接", systemImage: "doc.on.doc")
                }
                Button {
                    UIApplication.shared.open(SnapAnyService.webURL)
                } label: {
                    Label("打开 SnapAny 网页版", systemImage: "safari")
                }
            }

            Section("官方 API（可选）") {
                SecureField("SnapAny API Key", text: $apiKey)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                    .onChange(of: apiKey) { _, newValue in
                        SnapAnyService.shared.apiKey = newValue
                    }
                Text("Key 在 platform.snapany.com 创建（新用户 50 次免费额度）。"
                     + "只存本机，不上传、不内置。留空就用上面的网页版。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)

                Button {
                    Task { await parseAndDownload() }
                } label: {
                    HStack {
                        Label("解析并下载到本机", systemImage: "arrow.down.to.line")
                        Spacer()
                        if busy { ProgressView().scaleEffect(0.8) }
                    }
                }
                .disabled(busy || bvid.trimmingCharacters(in: .whitespaces).isEmpty)

                if !medias.isEmpty {
                    ForEach(medias) { media in
                        Button {
                            Task { await downloadOnly(media) }
                        } label: {
                            VStack(alignment: .leading, spacing: 3) {
                                Text(media.title).font(.subheadline).lineLimit(1)
                                Text(media.quality ?? media.mediaType)
                                    .font(.caption)
                                    .foregroundStyle(Theme.textDim)
                            }
                        }
                    }
                }
            }

            Section("已保存到本机") {
                if localFiles.isEmpty {
                    Text("还没有文件。下载后会出现在这里，也会出现在「文件」App 的本应用目录。")
                        .font(.caption)
                        .foregroundStyle(Theme.textDim)
                } else {
                    ForEach(localFiles, id: \.path) { file in
                        Button {
                            shareURL = file
                        } label: {
                            Label(file.lastPathComponent, systemImage: "film")
                                .lineLimit(1)
                        }
                        .swipeActions {
                            Button(role: .destructive) {
                                DeviceFileStore.shared.remove(file)
                                localFiles = DeviceFileStore.shared.files()
                            } label: {
                                Label("删除", systemImage: "trash")
                            }
                        }
                    }
                }
            }

            if let message {
                Section {
                    Text(message)
                        .font(.caption)
                        .foregroundStyle(Theme.pink)
                }
            }

            Section("桌面端脚本") {
                Text("python3 scripts/snapany_download.py \(bvid.isEmpty ? "<BV号>" : bvid) -o ~/Downloads")
                    .font(.caption.monospaced())
                    .foregroundStyle(Theme.textDim)
                Text("脚本同样走 SnapAny 官方 API，把 MP4 直接写到你指定的本机目录。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }
        }
        .navigationTitle("下载到本机")
        .onAppear {
            if bvid.isEmpty { bvid = initialBVID }
            localFiles = DeviceFileStore.shared.files()
        }
        .sheet(isPresented: Binding<Bool>(
            get: { shareURL != nil },
            set: { if !$0 { shareURL = nil } }
        )) {
            if let shareURL {
                ActivitySheet(url: shareURL)
            }
        }
    }

    private func parseAndDownload() async {
        busy = true
        defer { busy = false }
        do {
            let list = try await SnapAnyService.shared.extract(link: link)
            guard let first = list.first else { throw SnapAnyError.noVideo }
            medias = list
            let saved = try await SnapAnyService.shared.download(first)
            localFiles = DeviceFileStore.shared.files()
            message = "已保存到本机：\(saved.lastPathComponent)"
        } catch {
            message = error.localizedDescription
        }
    }

    private func downloadOnly(_ media: SnapAnyMedia) async {
        busy = true
        defer { busy = false }
        do {
            let saved = try await SnapAnyService.shared.download(media)
            localFiles = DeviceFileStore.shared.files()
            message = "已保存到本机：\(saved.lastPathComponent)"
        } catch {
            message = error.localizedDescription
        }
    }
}
