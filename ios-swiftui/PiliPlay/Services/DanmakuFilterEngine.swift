import Foundation

/// 弹幕屏蔽：关键词 / 正则 / 指定用户 / 弹幕类型。
/// 规则存 UserDefaults，默认值来自 Resources/Data/danmaku_rules.json。
final class DanmakuFilterEngine {
    static let shared = DanmakuFilterEngine()
    private let key = "piliplay.danmaku.rules"

    func rules() -> [FilterRule] {
        if let data = UserDefaults.standard.data(forKey: key),
           let list = try? JSONDecoder().decode([FilterRule].self, from: data) {
            return list
        }
        return Self.defaultRules
    }

    func save(_ rules: [FilterRule]) {
        guard let data = try? JSONEncoder().encode(rules) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func restoreDefaults() {
        UserDefaults.standard.removeObject(forKey: key)
    }

    func apply(_ list: [DanmakuItem]) -> [DanmakuItem] {
        let active = rules().filter { $0.enabled }
        guard !active.isEmpty else { return list }
        return list.filter { item in
            for rule in active {
                if !rule.targetUser.isEmpty, item.text.contains(rule.targetUser) { return false }
                if !rule.keyword.isEmpty {
                    if rule.isRegex {
                        if (try? NSRegularExpression(pattern: rule.keyword))?
                            .firstMatch(in: item.text, range: NSRange(item.text.startIndex..., in: item.text)) != nil {
                            return false
                        }
                    } else if item.text.localizedCaseInsensitiveContains(rule.keyword) {
                        return false
                    }
                }
                if rule.mode >= 0 && rule.mode <= 2 {
                    let expected = [1, 5, 4][rule.mode]
                    if item.mode == expected { return false }
                }
            }
            return true
        }
    }

    private static let defaultRules: [FilterRule] = [
        FilterRule(id: "d1", keyword: "", isRegex: false, targetUser: "", mode: 3, enabled: false),
    ]
}
