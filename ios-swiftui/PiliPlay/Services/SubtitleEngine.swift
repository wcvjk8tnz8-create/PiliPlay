import Foundation
import SwiftUI

/// 双语字幕：B 站 BCC JSON → 时间轴 cues，按当前播放时间叠加。
final class SubtitleEngine {
    static let shared = SubtitleEngine()

    func load(track: SubtitleTrack) async -> [SubtitleCue] {
        guard let url = track.url else { return [] }
        var req = URLRequest(url: url, timeoutInterval: 15)
        req.setValue(API.referer, forHTTPHeaderField: "Referer")
        req.setValue(API.ua, forHTTPHeaderField: "User-Agent")
        guard let data = try? await URLSession.shared.data(for: req).0,
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let body = json["body"] as? [[String: Any]] else { return [] }
        return body.compactMap { item in
            guard let content = item["content"] as? String else { return nil }
            let from = (item["from"] as? NSNumber)?.doubleValue ?? 0
            let to = (item["to"] as? NSNumber)?.doubleValue ?? 0
            return SubtitleCue(from: from, to: to, content: content)
        }
    }

    func active(_ cues: [SubtitleCue], at time: Double) -> [SubtitleCue] {
        cues.filter { time >= $0.from && time <= $0.to }
    }

    /// 双语：中文轨 + 英文轨同一时间窗拼成上下两行
    func merge(chinese: [SubtitleCue], english: [SubtitleCue], at time: Double) -> (String, String) {
        let c = active(chinese, at: time).map { $0.content }.joined(separator: "\n")
        let e = active(english, at: time).map { $0.content }.joined(separator: "\n")
        return (c, e)
    }
}

/// 播放器上方的字幕叠加层（由 VideoDetailView 的 onProgress 驱动）
struct SubtitleOverlay: View {
    let chinese: String
    let english: String

    init(chinese: String, english: String) {
        self.chinese = chinese
        self.english = english
    }

    init(chineseCues: [SubtitleCue], englishCues: [SubtitleCue], time: Double) {
        let pair = SubtitleEngine.shared.merge(
            chinese: chineseCues, english: englishCues, at: time
        )
        self.chinese = pair.0
        self.english = pair.1
    }

    private var fontSize: CGFloat {
        CGFloat(SettingsStore.double(SettingsStore.subtitleFontSize))
    }
    private var outline: Bool { SettingsStore.bool(SettingsStore.subtitleOutline) }
    private var enabled: Bool { SettingsStore.bool(SettingsStore.subtitleEnabled) }

    var body: some View {
        Group {
            if enabled && (!chinese.isEmpty || !english.isEmpty) {
                VStack(spacing: 2) {
                    if !chinese.isEmpty {
                        Text(chinese)
                            .font(.system(size: fontSize, weight: .medium))
                            .foregroundStyle(.white)
                            .shadow(color: .black, radius: outline ? 3 : 0)
                    }
                    if !english.isEmpty {
                        Text(english)
                            .font(.system(size: fontSize - 2, weight: .regular))
                            .foregroundStyle(.white.opacity(0.92))
                            .shadow(color: .black, radius: outline ? 3 : 0)
                    }
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
                .padding(.vertical, 6)
                .background(Color.black.opacity(0.32), in: RoundedRectangle(cornerRadius: 6))
                .padding(.bottom, 18)
                .allowsHitTesting(false)
            }
        }
    }
}
