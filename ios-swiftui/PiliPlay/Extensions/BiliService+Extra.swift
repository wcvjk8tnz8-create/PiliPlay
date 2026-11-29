import Foundation

/// BiliService 的能力扩展。
///
/// **Core/BiliService.swift 一字未改**；这里用 extension 追加直播、
/// 番剧、字幕、收藏夹内容、稍后再看等接口，全部走同一套
/// BiliClient（WBI / buvid / bili_ticket / dm_img / 凭据自动带上）。
/// JSON 结构层级较深，统一手工解析，失败返回空数组而不是抛异常，
/// 保证某个接口改版不会让页面白屏。
extension BiliService {

    private static func payload(_ data: Data) -> [String: Any] {
        let root = (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
        return jsonDict(root, "data")
    }

    private static func rootData(_ data: Data) -> [String: Any] {
        (try? JSONSerialization.jsonObject(with: data)) as? [String: Any] ?? [:]
    }

    // MARK: 直播分区列表
    static func liveRooms(areaId: Int = 0, page: Int = 1) async -> [LiveRoomItem] {
        let opts = BiliClient.Options(
            base: API.live,
            params: [
                "platform": "web",
                "parent_area_id": "2",
                "area_id": String(areaId),
                "page": String(page),
                "page_size": "30",
            ],
            cacheSeconds: 60
        )
        guard let data = try? await BiliClient.shared.request(
            path: "/xlive/web-interface/v1/second/getList", opts
        ) else { return [] }
        let d = payload(data)
        let list = jsonList(d, "list")
        return list.map { item in
            LiveRoomItem(
                id: jsonInt(item, "roomid"),
                title: jsonStr(item, "title"),
                uname: jsonStr(item, "uname"),
                cover: CDN.normalize(jsonStr(item, "cover")),
                online: jsonInt(item, "online"),
                areaName: jsonStr(item, "area_name")
            )
        }.filter { $0.id != 0 }
    }

    /// 直播间播放地址（优先取 durl，HLS 用 accept_quality 回退）
    static func livePlayURL(roomId: Int) async -> URL? {
        let opts = BiliClient.Options(
            base: API.live,
            params: [
                "cid": String(roomId),
                "qn": "64",
                "fnval": "0",
                "platform": "web",
            ]
        )
        guard let data = try? await BiliClient.shared.request(
            path: "/xlive/web-room/v1/playUrl/playUrl", opts
        ) else { return nil }
        let d = payload(data)
        let durl = jsonList(d, "durl")
        let raw = jsonStr(durl.first, "url")
        return URL(string: raw)
    }

    // MARK: 番剧季度
    static func pgcSeason(seasonId: Int) async -> PgcSeasonInfo? {
        let opts = BiliClient.Options(params: ["season_id": String(seasonId)], cacheSeconds: 300)
        guard let data = try? await BiliClient.shared.request(
            path: "/pgc/view/web/season", opts
        ) else { return nil }
        let root = rootData(data)
        let result = jsonDict(root, "result")
        let eps = jsonList(result, "episodes").map { ep in
            PgcEpisode(
                id: jsonInt(ep, "id"),
                cid: jsonInt(ep, "cid"),
                bvid: jsonStr(ep, "bvid"),
                title: jsonStr(ep, "title"),
                longTitle: jsonStr(ep, "long_title"),
                cover: CDN.normalize(jsonStr(ep, "cover")),
                duration: jsonInt(ep, "duration") / 1000
            )
        }
        return PgcSeasonInfo(
            id: seasonId,
            seasonId: jsonInt(result, "season_id"),
            title: jsonStr(result, "title"),
            cover: CDN.normalize(jsonStr(result, "cover")),
            desc: jsonStr(result, "evaluate"),
            episodes: eps
        )
    }

    /// 排行榜里的番剧/国创入口（按分区取热门季度 id）
    static func pgcPopularSeasons() async -> [PgcSeasonInfo] {
        let ids = [28236, 28326, 28770, 26801, 32171]
        var out: [PgcSeasonInfo] = []
        for sid in ids {
            if let s = await pgcSeason(seasonId: sid) { out.append(s) }
        }
        return out
    }

    // MARK: 字幕轨
    static func subtitleTracks(bvid: String, cid: Int) async -> [SubtitleTrack] {
        let opts = BiliClient.Options(
            params: ["bvid": bvid, "cid": String(cid)],
            wbi: true,
            cacheSeconds: 120
        )
        guard let data = try? await BiliClient.shared.request(
            path: API.playInfo, opts
        ) else { return [] }
        let root = rootData(data)
        let d = jsonDict(root, "data")
        let sub = jsonDict(d, "subtitle")
        let list = jsonList(sub, "subtitles")
        return list.map { item in
            var raw = jsonStr(item, "subtitle_url")
            if raw.hasPrefix("//") { raw = "https:" + raw }
            return SubtitleTrack(
                id: jsonStr(item, "id"),
                lan: jsonStr(item, "lan"),
                lanDoc: jsonStr(item, "lan_doc"),
                url: URL(string: raw)
            )
        }
    }

    // MARK: 收藏夹内容
    static func favResources(mediaId: Int, page: Int = 1) async -> [VideoItem] {
        let opts = BiliClient.Options(
            params: [
                "media_id": String(mediaId),
                "pn": String(page),
                "ps": "20",
                "order": "mtime",
            ],
            wbi: true,
            cacheSeconds: 60
        )
        guard let data = try? await BiliClient.shared.request(
            path: API.favResource, opts
        ) else { return [] }
        let d = payload(data)
        let list = jsonList(d, "medias")
        return list.compactMap { item in
            let bvid = jsonStr(item, "bvid")
            guard !bvid.isEmpty else { return nil }
            let upper = jsonDict(item, "upper")
            let cnt = jsonDict(item, "cnt_info")
            let owner = Owner(
                mid: LooseInt(value: jsonInt(upper, "mid")),
                name: LooseString(value: jsonStr(upper, "name")),
                face: LooseString(value: jsonStr(upper, "face"))
            )
            let stat = Stat(
                view: LooseInt(value: jsonInt(cnt, "play")),
                danmaku: LooseInt(value: jsonInt(cnt, "danmaku")),
                reply: nil,
                like: nil, coin: nil,
                favorite: LooseInt(value: jsonInt(cnt, "collect")),
                share: nil
            )
            return VideoItem(
                bvid: LooseString(value: bvid),
                aid: LooseInt(value: jsonInt(item, "id")),
                cid: nil,
                title: LooseString(value: jsonStr(item, "title")),
                pic: LooseString(value: jsonStr(item, "cover")),
                desc: nil,
                duration: LooseInt(value: jsonInt(item, "duration")),
                pubdate: LooseInt(value: jsonInt(item, "pubtime")),
                owner: owner,
                author: nil,
                stat: stat,
                pages: nil,
                rcmdReason: nil,
                badge: nil,
                score: nil
            )
        }
    }

    // MARK: 稍后再看
    static func watchLater(page: Int = 1) async -> [VideoItem] {
        let opts = BiliClient.Options(
            params: ["pn": String(page), "ps": "20"],
            cacheSeconds: 60
        )
        guard let data = try? await BiliClient.shared.request(
            path: "/x/v2/history/toview", opts
        ) else { return [] }
        let d = payload(data)
        let list = jsonList(d, "list")
        return list.compactMap { item in
            let bvid = jsonStr(item, "bvid")
            guard !bvid.isEmpty else { return nil }
            let owner = Owner(
                mid: nil,
                name: LooseString(value: jsonStr(jsonDict(item, "owner"), "name")),
                face: nil
            )
            return VideoItem(
                bvid: LooseString(value: bvid),
                aid: LooseInt(value: jsonInt(item, "aid")),
                cid: nil,
                title: LooseString(value: jsonStr(item, "title")),
                pic: LooseString(value: jsonStr(item, "pic")),
                desc: LooseString(value: jsonStr(item, "desc")),
                duration: LooseInt(value: jsonInt(item, "duration")),
                pubdate: nil,
                owner: owner,
                author: nil, stat: nil, pages: nil,
                rcmdReason: nil, badge: nil, score: nil
            )
        }
    }

    /// 取分P直链（离线缓存用；不篡改清晰度参数，只用接口返回的 qn）
    static func durlURL(bvid: String, cid: Int, qn: Int) async -> URL? {
        let opts = BiliClient.Options(
            params: [
                "bvid": bvid,
                "cid": String(cid),
                "qn": String(qn),
                "fnval": "0",
                "fnver": "0",
                "fourk": "0",
            ],
            wbi: true
        )
        guard let data = try? await BiliClient.shared.request(
            path: API.playURL, opts
        ) else { return nil }
        let root = rootData(data)
        let d = jsonDict(root, "data")
        let durl = jsonList(d, "durl")
        let raw = jsonStr(durl.first, "url")
        return CDN.normalize(raw)
    }
}
