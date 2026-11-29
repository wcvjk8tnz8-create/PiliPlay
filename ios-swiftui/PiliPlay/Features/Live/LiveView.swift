import SwiftUI
import AVFoundation

/// 直播：分区列表 → 直播间（尝试播放接口返回的直链，或交给系统打开）
struct LiveView: View {
    @State private var rooms: [LiveRoomItem] = []
    @State private var loading = false
    @State private var error: String?

    var body: some View {
        Group {
            if loading && rooms.isEmpty {
                ProgressView().frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let error, rooms.isEmpty {
                VStack(spacing: 12) {
                    Text(error).font(.subheadline).foregroundStyle(Theme.textDim)
                    Button("重试") { Task { await load() } }
                }.frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if rooms.isEmpty {
                Text("暂无直播").foregroundStyle(Theme.textDim)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List(rooms) { room in
                    NavigationLink {
                        LiveRoomView(room: room)
                    } label: {
                        HStack(spacing: 12) {
                            RemoteImage(url: room.cover) {
                                Rectangle().fill(Color.gray.opacity(0.12))
                            }
                            .aspectRatio(16 / 9, contentMode: .fill)
                            .frame(width: 120)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            VStack(alignment: .leading, spacing: 5) {
                                PiliPlayText(text: room.title, size: 14, weight: .medium)
                                    .lineLimit(2)
                                Text(room.uname).font(.caption).foregroundStyle(Theme.textDim)
                                HStack(spacing: 8) {
                                    Label(Format.count(room.online), systemImage: "eye.fill")
                                    Text(room.areaName)
                                }
                                .font(.caption2)
                                .foregroundStyle(Theme.textFaint)
                            }
                        }
                        .padding(.vertical, 4)
                    }
                }
                .listStyle(.plain)
            }
        }
        .navigationTitle("直播")
        .refreshable { await load() }
        .task { await load() }
    }

    private func load() async {
        guard !loading else { return }
        loading = true
        error = nil
        defer { loading = false }
        let list = await BiliService.liveRooms()
        rooms = list
        if list.isEmpty { error = "直播接口暂未返回数据，可稍后重试" }
    }
}

struct LiveRoomView: View {
    let room: LiveRoomItem

    @State private var playURL: URL?
    @State private var message: String?

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                if let playURL {
                    BiliPlayerView(url: playURL, danmakus: [], onQualityChange: nil, onProgress: nil)
                        .background(Color.black)
                } else {
                    RemoteImage(url: room.cover) {
                        Rectangle().fill(Color.gray.opacity(0.12))
                    }
                    .aspectRatio(16 / 9, contentMode: .fill)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }

                PiliPlayText(text: room.title, size: 17, weight: .semibold)
                HStack(spacing: 12) {
                    Text(room.uname)
                    Label(Format.count(room.online), systemImage: "eye.fill")
                    Text(room.areaName)
                }
                .font(.caption)
                .foregroundStyle(Theme.textDim)

                HStack(spacing: 10) {
                    Button {
                        ExternalLinkOpener.openSystem("https://live.bilibili.com/\(room.id)")
                    } label: {
                        Label("打开直播间", systemImage: "arrow.up.right.square")
                    }
                    .buttonStyle(.bordered)

                    Button {
                        UIPasteboard.general.string = "https://live.bilibili.com/\(room.id)"
                        message = "直播间链接已复制"
                    } label: {
                        Label("复制链接", systemImage: "doc.on.doc")
                    }
                    .buttonStyle(.bordered)
                }

                if let message { Text(message).font(.caption).foregroundStyle(Theme.pink) }
            }
            .padding()
        }
        .navigationTitle("直播间")
        .task {
            playURL = await BiliService.livePlayURL(roomId: room.id)
        }
    }
}
