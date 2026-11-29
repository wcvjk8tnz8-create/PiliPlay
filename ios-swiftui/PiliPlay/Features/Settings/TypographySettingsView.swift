import SwiftUI

/// 双字体设置：中文一套、英文 / 数字一套，全局预览。
struct TypographySettingsView: View {
    @State private var enabled = SettingsStore.bool(SettingsStore.dualFontEnabled)
    @State private var chinese = SettingsStore.string(SettingsStore.chineseFont)
    @State private var latin = SettingsStore.string(SettingsStore.latinFont)

    private var families: [String] {
        [""] + PiliPlayFont.availableFamilies()
    }

    var body: some View {
        List {
            Section("开关") {
                Toggle("中英文分别使用不同字体", isOn: Binding<Bool>(
                    get: { enabled },
                    set: { enabled = $0; SettingsStore.set($0, for: SettingsStore.dualFontEnabled) }
                ))
                Text("开启后，含 CJK 字符的文本用中文字体，其余用拉丁字体；"
                     + "关闭则统一系统字体。新增页面与全局默认字体都会跟随。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("中文字体") {
                Picker("字体族", selection: Binding<String>(
                    get: { chinese },
                    set: { chinese = $0; SettingsStore.set($0, for: SettingsStore.chineseFont) }
                )) {
                    Text("系统默认").tag("")
                    ForEach(families.filter { !$0.isEmpty }, id: \.self) { name in
                        Text(name).font(.custom(name, size: 14)).tag(name)
                    }
                }
            }

            Section("英文 / 数字字体") {
                Picker("字体族", selection: Binding<String>(
                    get: { latin },
                    set: { latin = $0; SettingsStore.set($0, for: SettingsStore.latinFont) }
                )) {
                    Text("系统默认").tag("")
                    ForEach(families.filter { !$0.isEmpty }, id: \.self) { name in
                        Text(name).font(.custom(name, size: 14)).tag(name)
                    }
                }
            }

            Section("预览") {
                PiliPlayText(text: "哔哩滑滑 · 双字体预览", size: 18, weight: .semibold)
                PiliPlayText(text: "PiliPlay 2026 · Hello 12345", size: 16)
                PiliPlayText(text: "中文用一套字体，English uses another.", size: 14)
            }
        }
        .navigationTitle("中英文字体")
    }
}
