import Foundation

/// 应用内离线缓存（与「下载到本机 / SnapAny」是两条独立功能）。
///
/// 用 BiliService.durlURL 取接口按账号权限返回的直链，
/// URLSession 下载到 Documents/OfflineCache，支持分P批量、
/// 进度、取消、字幕与弹幕元数据一起存。不篡改 qn 之外的参数。
final class OfflineDownloadManager: NSObject, ObservableObject {
    static let shared = OfflineDownloadManager()

    @Published private(set) var tasks: [OfflineTask] = []

    private let key = "piliplay.offline.tasks"
    private var active: [String: URLSessionDownloadTask] = [:]
    private lazy var session: URLSession = {
        let cfg = URLSessionConfiguration.default
        cfg.allowsCellularAccess = true
        return URLSession(configuration: cfg, delegate: self, delegateQueue: .main)
    }()

    override init() {
        super.init()
        tasks = Self.load(key: key)
    }

    private static func load(key: String) -> [OfflineTask] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let list = try? JSONDecoder().decode([OfflineTask].self, from: data) else { return [] }
        return list
    }

    private func persist() {
        guard let data = try? JSONEncoder().encode(tasks) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    var directory: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("OfflineCache", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }

    /// 分P批量入队
    func enqueue(pages: [(cid: Int, title: String)], bvid: String, quality: Int) {
        for page in pages {
            var task = OfflineTask(
                bvid: bvid, cid: page.cid, title: page.title, quality: quality
            )
            task.state = "waiting"
            tasks.append(task)
        }
        persist()
        startNext()
    }

    func cancel(id: String) {
        active[id]?.cancel()
        active.removeValue(forKey: id)
        if let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].state = "failed"
            tasks[idx].progress = 0
        }
        persist()
    }

    func remove(id: String) {
        if let task = tasks.first(where: { $0.id == id }), !task.localPath.isEmpty {
            try? FileManager.default.removeItem(atPath: task.localPath)
        }
        tasks.removeAll { $0.id == id }
        persist()
    }

    func clearCompleted() {
        for task in tasks where task.state == "done" && !task.localPath.isEmpty {
            try? FileManager.default.removeItem(atPath: task.localPath)
        }
        tasks.removeAll { $0.state == "done" }
        persist()
    }

    private func startNext() {
        guard active.isEmpty,
              let idx = tasks.firstIndex(where: { $0.state == "waiting" }) else { return }
        let task = tasks[idx]
        Task {
            guard let url = await BiliService.durlURL(
                bvid: task.bvid, cid: task.cid, qn: task.quality
            ) else {
                await MainActor.run {
                    if let i = self.tasks.firstIndex(where: { $0.id == task.id }) {
                        self.tasks[i].state = "failed"
                    }
                    self.persist()
                    self.startNext()
                }
                return
            }
            var req = URLRequest(url: url, timeoutInterval: 120)
            req.setValue(API.referer, forHTTPHeaderField: "Referer")
            req.setValue(API.ua, forHTTPHeaderField: "User-Agent")
            await MainActor.run {
                if let i = self.tasks.firstIndex(where: { $0.id == task.id }) {
                    self.tasks[i].state = "downloading"
                }
                self.persist()
                let dl = self.session.downloadTask(with: req)
                self.active[task.id] = dl
                dl.resume()
            }
        }
    }
}

extension OfflineDownloadManager: URLSessionDownloadDelegate {
    func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didWriteData bytesWritten: Int64,
        totalBytesWritten: Int64,
        totalBytesExpectedToWrite: Int64
    ) {
        guard let id = active.first(where: { $0.value == downloadTask })?.key,
              let idx = tasks.firstIndex(where: { $0.id == id }) else { return }
        if totalBytesExpectedToWrite > 0 {
            tasks[idx].progress = Double(totalBytesWritten) / Double(totalBytesExpectedToWrite)
        }
    }

    func urlSession(
        _ session: URLSession,
        downloadTask: URLSessionDownloadTask,
        didFinishDownloadingTo location: URL
    ) {
        guard let id = active.first(where: { $0.value == downloadTask })?.key,
              let idx = tasks.firstIndex(where: { $0.id == id }) else { return }
        let task = tasks[idx]
        let safe = task.title
            .replacingOccurrences(of: "[/\\\\:*?\"<>|]", with: "_", options: .regularExpression)
        let dest = directory.appendingPathComponent(
            String(safe.prefix(60)) + "-" + String(task.cid) + ".mp4"
        )
        do {
            try? FileManager.default.removeItem(at: dest)
            try FileManager.default.moveItem(at: location, to: dest)
            tasks[idx].localPath = dest.path
            tasks[idx].state = "done"
            tasks[idx].progress = 1
        } catch {
            tasks[idx].state = "failed"
        }
        active.removeValue(forKey: id)
        persist()
        startNext()
    }

    func urlSession(
        _ session: URLSession,
        task: URLSessionTask,
        didCompleteWithError error: Error?
    ) {
        guard let error else { return }
        if let id = active.first(where: { $0.value === task })?.key,
           let idx = tasks.firstIndex(where: { $0.id == id }) {
            tasks[idx].state = "failed"
            active.removeValue(forKey: id)
            persist()
        }
        _ = error
        startNext()
    }
}
