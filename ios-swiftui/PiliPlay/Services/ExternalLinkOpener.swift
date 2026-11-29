import Foundation
import SwiftUI
import SafariServices
import UIKit

/// 外链统一入口（对齐 Flutter 版 LinkOpener）。
///
/// LiveContainer 之类容器里 guest app 不是独立进程，系统只认宿主
/// Info.plist，且宿主会 hook 掉 openURL —— 表现为「点了没反应」。
/// 所以默认走**纯 SwiftUI 链接卡片**：链接一定看得见、一定能复制，
/// 四种打开方式任一失败都不影响页面本身。
enum ExternalLinkOpener {
    static var forceInApp: Bool { SettingsStore.bool(SettingsStore.forceInAppLinks) }

    static func normalize(_ raw: String) -> String {
        let s = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        if s.hasPrefix("//") { return "https:" + s }
        if s.contains("://") { return s }
        return "https://" + s
    }

    static func copy(_ link: String) {
        UIPasteboard.general.string = link
    }

    static func openSystem(_ link: String) {
        guard let url = URL(string: normalize(link)) else { return }
        UIApplication.shared.open(url, options: [:], completionHandler: nil)
    }

    static func openInApp(_ link: String) {
        guard let url = URL(string: normalize(link)) else { return }
        let scenes = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
        guard let window = scenes.flatMap({ $0.windows }).first(where: { $0.isKeyWindow }),
              let vc = window.rootViewController else { return }
        var top = vc
        while let presented = top.presentedViewController { top = presented }
        top.present(SFSafariViewController(url: url), animated: true)
    }
}

/// 纯 SwiftUI 链接卡片（零插件、容器里必定可见）
struct LinkCardView: View {
    let url: String
    let reason: String

    @State private var copied = false
    @State private var message: String?

    private var link: String { ExternalLinkOpener.normalize(url) }

    var body: some View {
        List {
            Section("链接") {
                Text(link)
                    .font(.footnote)
                    .textSelection(.enabled)
                Button {
                    ExternalLinkOpener.copy(link)
                    copied = true
                    message = "已复制，可粘贴到 Safari"
                } label: {
                    Label(copied ? "已复制" : "复制链接", systemImage: "doc.on.doc")
                }
            }

            Section("打开方式") {
                Button {
                    ExternalLinkOpener.openInApp(link)
                } label: {
                    Label("应用内网页（最可靠）", systemImage: "safari")
                }
                Button {
                    ExternalLinkOpener.openSystem(link)
                } label: {
                    Label("尝试系统浏览器", systemImage: "arrow.up.right.square")
                }
                Button {
                    let livecontainer = "livecontainer://open-web-page?url="
                        + (link.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? "")
                    ExternalLinkOpener.openSystem(livecontainer)
                } label: {
                    Label("交给 LiveContainer（弹框里选 Safari）", systemImage: "square.on.square")
                }
            }

            Section {
                Text(reason)
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
                Text("容器环境里系统跳转会被宿主接管；想让 Safari 真正弹出，"
                     + "只能把 IPA 用 AltStore / Sideloadly 装成独立 App。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            if let message {
                Section { Text(message).font(.caption).foregroundStyle(Theme.pink) }
            }
        }
        .navigationTitle("外部链接")
    }
}
