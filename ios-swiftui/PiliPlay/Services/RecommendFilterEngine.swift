import Foundation

/// 推荐过滤：屏蔽关键词 / UP 主 / 时长范围 / 已看过。
/// 与 Flutter 版 default_settings 同一口径，只作用于本地展示。
final class RecommendFilterEngine {
    static let shared = RecommendFilterEngine()
    private let key = "piliplay.recommend.filter"

    func current() -> RecommendFilter {
        if let data = UserDefaults.standard.data(forKey: key),
           let f = try? JSONDecoder().decode(RecommendFilter.self, from: data) {
            return f
        }
        return RecommendFilter()
    }

    func save(_ filter: RecommendFilter) {
        guard let data = try? JSONEncoder().encode(filter) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func apply(_ list: [VideoItem]) -> [VideoItem] {
        let f = current()
        return list.filter { item in
            let title = item.displayTitle
            let up = item.uploaderName
            if f.minDuration > 0 && item.durationSeconds < f.minDuration { return false }
            if f.maxDuration > 0 && item.durationSeconds > f.maxDuration { return false }
            for w in f.blockedWords where !w.isEmpty {
                if title.localizedCaseInsensitiveContains(w) { return false }
            }
            for u in f.blockedUps where !u.isEmpty {
                if up.localizedCaseInsensitiveContains(u) { return false }
            }
            return true
        }
    }
}
