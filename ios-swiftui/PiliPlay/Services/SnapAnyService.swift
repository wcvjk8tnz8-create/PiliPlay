import Foundation

struct SnapAnyMedia: Identifiable {
    let id = UUID()
    let title: String
    let url: URL
    let mediaType: String
    let quality: String?
}

enum SnapAnyError: LocalizedError {
    case noAPIKey
    case badResponse(Int)
    case noVideo
    case downloadFailed(Int)

    var errorDescription: String? {
        switch self {
        case .noAPIKey:
            return "未填 SnapAny API Key。可留空改用网页版，或去 platform.snapany.com 领取 50 次免费额度。"
        case .badResponse(let code):
            return "SnapAny 返回 HTTP \(code)，请检查 Key 与额度。"
        case .noVideo:
            return "该链接没有解析出可下载的视频。"
        case .downloadFailed(let code):
            return "下载直链失败（HTTP \(code)），可改用网页版手动保存。"
        }
    }
}

/// 「下载」= 直接到本机，不是应用内缓存。
///
/// 两条路径：
///   ① 网页版 https://snapany.com/zh/bilibili —— 复制 B 站链接，粘贴解析后存到设备
///   ② 官方 REST API https://api.snapany.com/openapi/v1/extract/post —— 需要用户
///      自己的 API Key（platform.snapany.com 可领 50 次免费额度），返回直链后
///      由 App 下载到 Documents/PiliPlay Downloads，再通过系统分享菜单
///      「存储到文件」。Key 只存在本机 UserDefaults，不上传、不内置。
///
/// 边界：不伪造登录态、不篡改参数、不绕过会员鉴权与计费；
/// 清晰度完全以 SnapAny 按该链接实际返回的为准。
final class SnapAnyService {
    static let shared = SnapAnyService()

    static let webURL = URL(string: "https://snapany.com/zh/bilibili")!
    static let apiURL = URL(string: "https://api.snapany.com/openapi/v1/extract/post")!

    private let keyName = "piliplay.snapany.key"

    var apiKey: String {
        get { UserDefaults.standard.string(forKey: keyName) ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: keyName) }
    }

    static func biliLink(bvid: String) -> String {
        "https://www.bilibili.com/video/\(bvid)"
    }

    func extract(link: String) async throws -> [SnapAnyMedia] {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw SnapAnyError.noAPIKey }

        var req = URLRequest(url: Self.apiURL, timeoutInterval: 25)
        req.httpMethod = "POST"
        req.setValue("Bearer \(key)", forHTTPHeaderField: "Authorization")
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.httpBody = try JSONSerialization.data(withJSONObject: ["url": link])

        let (data, response) = try await URLSession.shared.data(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? -1
        guard code == 200 else { throw SnapAnyError.badResponse(code) }

        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        let title = root["title"] as? String ?? "PiliPlay"
        let medias = root["medias"] as? [[String: Any]] ?? []
        let result: [SnapAnyMedia] = medias.compactMap { m in
            guard let raw = m["resource_url"] as? String,
                  let url = URL(string: raw) else { return nil }
            return SnapAnyMedia(
                title: title,
                url: url,
                mediaType: m["media_type"] as? String ?? "video",
                quality: m["quality"] as? String
            )
        }
        let videos = result.filter { $0.mediaType == "video" }
        return videos.isEmpty ? result : videos
    }

    func download(_ media: SnapAnyMedia) async throws -> URL {
        var req = URLRequest(url: media.url, timeoutInterval: 120)
        req.setValue(API.referer, forHTTPHeaderField: "Referer")
        req.setValue(API.ua, forHTTPHeaderField: "User-Agent")
        let (tmp, response) = try await URLSession.shared.download(for: req)
        let code = (response as? HTTPURLResponse)?.statusCode ?? -1
        guard code == 200 || code == 206 else {
            throw SnapAnyError.downloadFailed(code)
        }
        return try DeviceFileStore.shared.save(tmp, suggestedName: media.title)
    }
}
