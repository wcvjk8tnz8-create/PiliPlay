import SwiftUI

/// 弹幕屏蔽规则：关键词 / 正则 / 用户 / 类型，增删改与恢复默认。
struct DanmakuFilterView: View {
    @State private var rules: [FilterRule] = DanmakuFilterEngine.shared.rules()
    @State private var newKeyword = ""
    @State private var newIsRegex = false
    @State private var newMode = 3

    private let modeNames = ["滚动", "顶部", "底部", "全部类型"]

    var body: some View {
        List {
            Section("新增规则") {
                TextField("关键词或正则", text: $newKeyword)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                Toggle("使用正则表达式", isOn: $newIsRegex)
                Picker("屏蔽弹幕类型", selection: $newMode) {
                    ForEach(0..<4, id: \.self) { m in
                        Text(modeNames[m]).tag(m)
                    }
                }
                Button {
                    guard !newKeyword.isEmpty else { return }
                    rules.append(FilterRule(
                        keyword: newKeyword, isRegex: newIsRegex,
                        targetUser: "", mode: newMode, enabled: true
                    ))
                    newKeyword = ""
                    save()
                } label: {
                    Label("添加", systemImage: "plus.circle")
                }
            }

            Section("现有规则（\(rules.count)）") {
                if rules.isEmpty {
                    Text("暂无规则").font(.caption).foregroundStyle(Theme.textDim)
                } else {
                    ForEach(Array(rules.enumerated()), id: \.element.id) { idx, _ in
                        VStack(alignment: .leading, spacing: 4) {
                            Toggle(isOn: Binding<Bool>(
                                get: { rules[idx].enabled },
                                set: { rules[idx].enabled = $0; save() }
                            )) {
                                Text(rules[idx].keyword.isEmpty ? "（空关键词）" : rules[idx].keyword)
                                    .font(.subheadline)
                            }
                            Text("\(rules[idx].isRegex ? "正则" : "关键词") · \(modeNames[rules[idx].mode])")
                                .font(.caption2)
                                .foregroundStyle(Theme.textDim)
                        }
                    }
                    .onDelete { offsets in
                        rules.remove(atOffsets: offsets)
                        save()
                    }
                }
            }

            Section {
                Button("恢复默认规则") {
                    DanmakuFilterEngine.shared.restoreDefaults()
                    rules = DanmakuFilterEngine.shared.rules()
                }
                Text("规则在弹幕载入后于本地过滤，不上传、不影响接口请求。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }
        }
        .navigationTitle("弹幕屏蔽")
    }

    private func save() {
        DanmakuFilterEngine.shared.save(rules)
    }
}
