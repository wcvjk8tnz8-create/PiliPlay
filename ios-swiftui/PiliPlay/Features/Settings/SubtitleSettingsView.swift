import SwiftUI

/// 双语字幕设置：中/英轨、字号、描边、开关。
struct SubtitleSettingsView: View {
    @State private var enabled = SettingsStore.bool(SettingsStore.subtitleEnabled)
    @State private var chineseLan = SettingsStore.string(SettingsStore.subtitleChinese)
    @State private var englishLan = SettingsStore.string(SettingsStore.subtitleEnglish)
    @State private var fontSize = SettingsStore.double(SettingsStore.subtitleFontSize)
    @State private var outline = SettingsStore.bool(SettingsStore.subtitleOutline)

    private let languages = ["zh-CN", "zh-Hans", "zh-TW", "en-US", "ja-JP", "ko-KR", "auto"]

    var body: some View {
        List {
            Section("开关") {
                Toggle("播放时显示字幕", isOn: Binding<Bool>(
                    get: { enabled },
                    set: { enabled = $0; SettingsStore.set($0, for: SettingsStore.subtitleEnabled) }
                ))
                Text("视频有 CC 字幕时，可同时叠加中文轨与英文轨；无字幕轨则自动不显示。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("语言轨") {
                Picker("中文轨", selection: Binding<String>(
                    get: { chineseLan },
                    set: { chineseLan = $0; SettingsStore.set($0, for: SettingsStore.subtitleChinese) }
                )) {
                    ForEach(languages, id: \.self) { Text($0).tag($0) }
                }
                Picker("英文轨", selection: Binding<String>(
                    get: { englishLan },
                    set: { englishLan = $0; SettingsStore.set($0, for: SettingsStore.subtitleEnglish) }
                )) {
                    ForEach(languages, id: \.self) { Text($0).tag($0) }
                }
            }

            Section("样式") {
                HStack {
                    Text("字号")
                    Slider(value: Binding<Double>(
                        get: { fontSize },
                        set: { fontSize = $0; SettingsStore.set($0, for: SettingsStore.subtitleFontSize) }
                    ), in: 12...28, step: 1)
                    Text("\(Int(fontSize))").font(.caption.monospacedDigit()).frame(width: 32)
                }
                Toggle("黑色描边（亮画面可读）", isOn: Binding<Bool>(
                    get: { outline },
                    set: { outline = $0; SettingsStore.set($0, for: SettingsStore.subtitleOutline) }
                ))
            }

            Section("预览") {
                SubtitleOverlay(
                    chinese: "这是一条中文字幕",
                    english: "This is an English subtitle"
                )
                .frame(maxWidth: .infinity)
                .listRowBackground(Color.black.opacity(0.25))
            }
        }
        .navigationTitle("双语字幕")
    }
}
