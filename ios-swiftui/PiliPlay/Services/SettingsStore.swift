import Foundation
import SwiftUI

/// 统一设置读写。所有键都带 piliplay. 前缀，与 Flutter 版互不干扰。
enum SettingsStore {
    static let appearance = "piliplay.appearance"
    static let navLayout = "piliplay.navLayout"
    static let quality = "piliplay.quality"
    static let rate = "piliplay.rate"
    static let autoplay = "piliplay.autoplay"

    static let danmakuEnabled = "piliplay.danmaku.enabled"
    static let danmakuOpacity = "piliplay.danmaku.opacity"
    static let danmakuFontSize = "piliplay.danmaku.fontSize"
    static let danmakuArea = "piliplay.danmaku.area"

    static let chineseFont = "piliplay.font.chinese"
    static let latinFont = "piliplay.font.latin"
    static let dualFontEnabled = "piliplay.font.dualEnabled"

    static let subtitleEnabled = "piliplay.subtitle.enabled"
    static let subtitleChinese = "piliplay.subtitle.chinese"
    static let subtitleEnglish = "piliplay.subtitle.english"
    static let subtitleFontSize = "piliplay.subtitle.fontSize"
    static let subtitleOutline = "piliplay.subtitle.outline"

    static let forceInAppLinks = "piliplay.links.forceInApp"
    static let snapanyKey = "piliplay.snapany.key"

    static let defaults: [String: Any] = [
        appearance: 0,
        navLayout: NavLayout.sidebar.rawValue,
        quality: 64,
        rate: 1.0,
        autoplay: true,
        danmakuEnabled: true,
        danmakuOpacity: 0.85,
        danmakuFontSize: 16.0,
        danmakuArea: 0.75,
        chineseFont: "",
        latinFont: "",
        dualFontEnabled: true,
        subtitleEnabled: true,
        subtitleChinese: "zh-CN",
        subtitleEnglish: "en-US",
        subtitleFontSize: 17.0,
        subtitleOutline: true,
        forceInAppLinks: true,
        snapanyKey: "",
    ]

    static func string(_ key: String) -> String {
        UserDefaults.standard.object(forKey: key) as? String
            ?? (defaults[key] as? String ?? "")
    }

    static func double(_ key: String) -> Double {
        UserDefaults.standard.object(forKey: key) as? Double
            ?? (defaults[key] as? Double ?? 0)
    }

    static func bool(_ key: String) -> Bool {
        UserDefaults.standard.object(forKey: key) as? Bool
            ?? (defaults[key] as? Bool ?? false)
    }

    static func int(_ key: String) -> Int {
        UserDefaults.standard.object(forKey: key) as? Int
            ?? (defaults[key] as? Int ?? 0)
    }

    static func set(_ value: Any, for key: String) {
        UserDefaults.standard.set(value, forKey: key)
    }
}
