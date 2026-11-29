import Foundation

// MARK: - 直播
struct LiveRoomItem: Identifiable {
    let id: Int
    let title: String
    let uname: String
    let cover: URL?
    let online: Int
    let areaName: String
}

// MARK: - 番剧 / PGC
struct PgcEpisode: Identifiable {
    let id: Int
    let cid: Int
    let bvid: String
    let title: String
    let longTitle: String
    let cover: URL?
    let duration: Int
}

struct PgcSeasonInfo: Identifiable {
    let id: Int
    let seasonId: Int
    let title: String
    let cover: URL?
    let desc: String
    let episodes: [PgcEpisode]
}

// MARK: - 字幕
struct SubtitleTrack: Identifiable {
    let id: String
    let lan: String
    let lanDoc: String
    let url: URL?
}

struct SubtitleCue: Identifiable {
    let id = UUID()
    let from: Double
    let to: Double
    let content: String
}

// MARK: - 过滤规则
struct FilterRule: Codable, Identifiable {
    var id: String = UUID().uuidString
    var keyword: String = ""
    var isRegex: Bool = false
    var targetUser: String = ""
    var mode: Int = 0          // 0 滚动 / 1 顶部 / 2 底部 / 3 全部
    var enabled: Bool = true
}

struct RecommendFilter: Codable {
    var blockedWords: [String] = []
    var blockedUps: [String] = []
    var minDuration: Int = 0
    var maxDuration: Int = 0
    var hideWatched: Bool = false
}

// MARK: - 离线缓存任务
struct OfflineTask: Codable, Identifiable {
    var id: String = UUID().uuidString
    var bvid: String = ""
    var cid: Int = 0
    var title: String = ""
    var quality: Int = 64
    var state: String = "waiting"   // waiting / downloading / done / failed
    var progress: Double = 0
    var localPath: String = ""
    var createdAt: Double = Date().timeIntervalSince1970
}

// MARK: - 预设项
struct PresetItem: Identifiable {
    let id: String
    let value: Any
    let note: String
}
