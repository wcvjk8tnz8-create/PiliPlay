import Foundation

/// 出厂预设：与 Flutter 版同一口径 —— 只补缺失键，绝不覆盖用户改过的值。
/// 个人数据（buvid / blockUserID / quickFavId 等）刻意不进预设，
/// 否则所有人共用会串号并触发风控。
final class PresetStore {
    static let shared = PresetStore()

    private var cached: [String: Any]?

    private func load() -> [String: Any] {
        if let cached { return cached }
        var out: [String: Any] = [:]
        if let url = Bundle.main.url(forResource: "presets", withExtension: "json",
                                     subdirectory: "Resources/Data"),
           let data = try? Data(contentsOf: url),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            out = json
        } else {
            out = Self.fallback
        }
        cached = out
        return out
    }

    /// 安装后首次启动调用：只写不存在的键
    func applyMissingKeys() {
        let preset = load()
        for (key, value) in preset where UserDefaults.standard.object(forKey: key) == nil {
            UserDefaults.standard.set(value, forKey: key)
        }
    }

    /// 用户主动「恢复 PiliPlay 推荐设置」：强制覆盖
    func restoreAll() {
        for (key, value) in load() {
            UserDefaults.standard.set(value, forKey: key)
        }
    }

    func items() -> [PresetItem] {
        load().map { PresetItem(id: $0.key, value: $0.value, note: Self.notes[$0.key] ?? "推荐值") }
            .sorted { $0.id < $1.id }
    }

    private static let notes: [String: String] = [
        "piliplay.appearance": "跟随系统深浅色",
        "piliplay.quality": "默认 720P，按账号实际权限回退",
        "piliplay.danmaku.enabled": "默认开启弹幕",
        "piliplay.links.forceInApp": "容器环境默认用应用内链接卡片",
        "piliplay.font.dualEnabled": "中文 / 英文各用一套字体",
    ]

    /// Bundle 资源没被拷进去时的兜底（与 presets.json 一致）
    private static let fallback: [String: Any] = [
        "piliplay.appearance": 0,
        "piliplay.navLayout": "sidebar",
        "piliplay.quality": 64,
        "piliplay.rate": 1.0,
        "piliplay.autoplay": true,
        "piliplay.danmaku.enabled": true,
        "piliplay.danmaku.opacity": 0.85,
        "piliplay.danmaku.fontSize": 16.0,
        "piliplay.danmaku.area": 0.75,
        "piliplay.font.chinese": "",
        "piliplay.font.latin": "",
        "piliplay.font.dualEnabled": true,
        "piliplay.subtitle.enabled": true,
        "piliplay.subtitle.chinese": "zh-CN",
        "piliplay.subtitle.english": "en-US",
        "piliplay.subtitle.fontSize": 17.0,
        "piliplay.subtitle.outline": true,
        "piliplay.links.forceInApp": true,
        "piliplay.snapany.key": "",
    ]
}
