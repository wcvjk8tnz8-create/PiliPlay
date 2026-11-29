import SwiftUI

/// 推荐过滤：屏蔽词 / UP 主 / 时长范围。
struct RecommendFilterView: View {
    @State private var filter: RecommendFilter = RecommendFilterEngine.shared.current()
    @State private var newWord = ""
    @State private var newUp = ""

    var body: some View {
        List {
            Section("时长") {
                Stepper("最短 \(filter.minDuration / 60) 分", value: Binding<Int>(
                    get: { filter.minDuration / 60 },
                    set: { filter.minDuration = $0 * 60; save() }
                ), in: 0...60)
                Stepper("最长 \(filter.maxDuration == 0 ? "不限" : "\(filter.maxDuration / 60) 分")",
                        value: Binding<Int>(
                    get: { filter.maxDuration / 60 },
                    set: { filter.maxDuration = $0 * 60; save() }
                ), in: 0...180)
            }

            Section("屏蔽关键词") {
                HStack {
                    TextField("新增关键词", text: $newWord)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("添加") {
                        guard !newWord.isEmpty else { return }
                        filter.blockedWords.append(newWord)
                        newWord = ""
                        save()
                    }
                }
                ForEach(filter.blockedWords, id: \.self) { word in
                    Text(word).font(.subheadline)
                }
                .onDelete { offsets in
                    filter.blockedWords.remove(atOffsets: offsets)
                    save()
                }
            }

            Section("屏蔽 UP 主") {
                HStack {
                    TextField("UP 主名字", text: $newUp)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("添加") {
                        guard !newUp.isEmpty else { return }
                        filter.blockedUps.append(newUp)
                        newUp = ""
                        save()
                    }
                }
                ForEach(filter.blockedUps, id: \.self) { up in
                    Text(up).font(.subheadline)
                }
                .onDelete { offsets in
                    filter.blockedUps.remove(atOffsets: offsets)
                    save()
                }
            }

            Section {
                Button("清空全部过滤") {
                    filter = RecommendFilter()
                    save()
                }
                Text("只作用于本地展示，不改接口参数、不上传任何列表。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }
        }
        .navigationTitle("推荐过滤")
    }

    private func save() {
        RecommendFilterEngine.shared.save(filter)
    }
}
