import Foundation
import SwiftUI
import UIKit

/// 文件落到 App 的 Documents 目录。
/// Info.plist 已开 UIFileSharingEnabled / LSSupportsOpeningDocumentsInPlace，
/// 「文件」App 里可直接看到；分享菜单还能再「存储到文件」到任意位置。
final class DeviceFileStore {
    static let shared = DeviceFileStore()

    var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("PiliPlay Downloads", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    func save(_ tmp: URL, suggestedName: String) throws -> URL {
        let safe = suggestedName
            .replacingOccurrences(of: "[/\\\\:*?\"<>|]", with: "_", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        let base = safe.isEmpty
            ? "PiliPlay-\(Int(Date().timeIntervalSince1970))"
            : String(safe.prefix(80))
        var dest = directory.appendingPathComponent(base + ".mp4")
        var index = 1
        while FileManager.default.fileExists(atPath: dest.path) {
            dest = directory.appendingPathComponent(base + "-\(index).mp4")
            index += 1
        }
        try FileManager.default.moveItem(at: tmp, to: dest)
        return dest
    }

    func files() -> [URL] {
        let urls = (try? FileManager.default.contentsOfDirectory(
            at: directory,
            includingPropertiesForKeys: nil,
            options: .skipsHiddenFiles
        )) ?? []
        return urls.sorted { $0.lastPathComponent < $1.lastPathComponent }
    }

    func remove(_ url: URL) {
        try? FileManager.default.removeItem(at: url)
    }
}

/// 系统分享面板（「存储到文件」/ 传到其它 App）
struct ActivitySheet: UIViewControllerRepresentable {
    let url: URL

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: [url], applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
