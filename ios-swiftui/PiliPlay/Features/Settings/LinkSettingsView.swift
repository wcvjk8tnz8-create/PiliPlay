import SwiftUI

/// 外链兼容模式：容器环境默认开启，直接给可见的链接卡片。
struct LinkSettingsView: View {
    @State private var forceInApp = SettingsStore.bool(SettingsStore.forceInAppLinks)

    private let samples = [
        "https://github.com/wcvjk8tnz8-create/PiliPlay",
        "https://snapany.com/zh/bilibili",
        "https://www.bilibili.com",
    ]

    var body: some View {
        List {
            Section("兼容模式") {
                Toggle("外部链接一律先用应用内卡片", isOn: Binding<Bool>(
                    get: { forceInApp },
                    set: { forceInApp = $0; SettingsStore.set($0, for: SettingsStore.forceInAppLinks) }
                ))
                Text("LiveContainer 等容器里 guest app 不是独立进程，系统只认宿主 "
                     + "Info.plist，宿主还会 hook 掉 openURL —— 直接跳系统浏览器常常没反应。"
                     + "开启后链接一定可见、一定能复制。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("试一个链接") {
                ForEach(samples, id: \.self) { sample in
                    NavigationLink {
                        LinkCardView(url: sample, reason: "兼容模式预览")
                    } label: {
                        Text(sample).font(.caption).lineLimit(1)
                    }
                }
            }

            Section {
                Text("想让系统 Safari 真正弹出，只能把 IPA 用 AltStore / Sideloadly "
                     + "装成独立 App；作为 guest 运行无法强制。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }
        }
        .navigationTitle("外部链接")
    }
}
