import Foundation
import SwiftUI
import UIKit

/// 双字体：中文一套、英文 / 数字一套。
///
/// SwiftUI 没有「按 script 自动 fallback」的公开 API，这里按文本内容
/// 是否含 CJK 字面来选择字体族，做到「中文全局一套、英文全局一套」。
/// 字体从系统已安装字体族里选，不需要内置字体文件，也不会影响 Core。
enum PiliPlayFont {
    static var chineseName: String { SettingsStore.string(SettingsStore.chineseFont) }
    static var latinName: String { SettingsStore.string(SettingsStore.latinFont) }
    static var enabled: Bool { SettingsStore.bool(SettingsStore.dualFontEnabled) }

    static func availableFamilies() -> [String] {
        UIFont.familyNames.sorted()
    }

    static func forText(_ text: String, size: CGFloat, weight: Font.Weight = .regular) -> Font {
        guard enabled else { return .system(size: size, weight: weight) }
        let name = containsCJK(text) ? chineseName : latinName
        guard !name.isEmpty else { return .system(size: size, weight: weight) }
        return .custom(name, size: size).weight(weight)
    }

    static func containsCJK(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            (0x4E00...0x9FFF).contains(scalar.value)
                || (0x3400...0x4DBF).contains(scalar.value)
                || (0x3040...0x30FF).contains(scalar.value)
                || (0xAC00...0xD7AF).contains(scalar.value)
        }
    }
}

/// 走双字体的文本组件。新增页面统一用它；旧页面保持原样以稳定编译。
struct PiliPlayText: View {
    let text: String
    var size: CGFloat = 15
    var weight: Font.Weight = .regular
    var color: Color? = nil

    var body: some View {
        Text(text)
            .font(PiliPlayFont.forText(text, size: size, weight: weight))
            .foregroundStyle(color ?? Color.primary)
    }
}

/// 根视图挂一次：让所有「未显式指定 .font」的 Text 继承拉丁/中文默认族。
struct GlobalTypography: ViewModifier {
    func body(content: Content) -> some View {
        let name = PiliPlayFont.enabled ? PiliPlayFont.latinName : ""
        return content.font(name.isEmpty ? nil : Font.custom(name, size: 15))
    }
}

extension View {
    func ppGlobalTypography() -> some View { modifier(GlobalTypography()) }
}
