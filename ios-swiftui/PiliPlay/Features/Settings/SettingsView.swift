import SwiftUI
import Foundation

struct SettingsView: View {
    @AppStorage("piliplay.appearance") private var appearance = 0
    @AppStorage("piliplay.quality") private var quality = 64
    @AppStorage("piliplay.danmaku.enabled") private var danmakuEnabled = true
    @AppStorage("piliplay.danmaku.opacity") private var danmakuOpacity = 0.85
    @AppStorage("piliplay.danmaku.fontSize") private var danmakuFontSize = 16.0
    @AppStorage("piliplay.danmaku.area") private var danmakuArea = 0.75
    @AppStorage("piliplay.autoplay") private var autoplay = true
    @AppStorage("piliplay.rate") private var playbackRate = 1.0
    @AppStorage("piliplay.navLayout") private var navLayout = NavLayout.sidebar.rawValue
    @AppStorage("piliplay.snapany.key") private var snapanyKey = ""

    @State private var cacheCleared = false

    private let qualities = [16, 32, 64, 80, 112, 116]

    var body: some View {
        Form {
            Section("外观") {
                Picker("主题", selection: $appearance) {
                    Text("跟随系统").tag(0)
                    Text("浅色").tag(1)
                    Text("深色").tag(2)
                }
                Picker("导航布局", selection: $navLayout) {
                    Text("侧边栏").tag(NavLayout.sidebar.rawValue)
                    Text("顶部胶囊标签栏").tag(NavLayout.capsule.rawValue)
                }
                Text("Liquid Glass 观感：玻璃胶囊 + 折射高光 + 纯深色底，"
                     + "不使用彩色渐变壁纸。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("下载到本机（SnapAny）") {
                SecureField("SnapAny API Key（可选）", text: $snapanyKey)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                NavigationLink("打开下载页") { DeviceDownloadView() }
                Text("「下载」= 通过 SnapAny 把 MP4 直接存到设备；"
                     + "应用内离线缓存是另一项功能。Key 在 platform.snapany.com 领取，"
                     + "留空可用网页版。不伪造登录态、不绕过会员鉴权。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("功能入口") {
                NavigationLink("全部功能") { AllFeaturesView() }
                NavigationLink("弹幕屏蔽") { DanmakuFilterView() }
                NavigationLink("推荐过滤") { RecommendFilterView() }
                NavigationLink("中英文字体") { TypographySettingsView() }
                NavigationLink("双语字幕") { SubtitleSettingsView() }
                NavigationLink("外部链接兼容") { LinkSettingsView() }
                NavigationLink("推荐设置") { PresetView() }
                NavigationLink("离线缓存") { OfflineCacheView() }
                NavigationLink("直播") { LiveView() }
                NavigationLink("番剧 / 国创") { PgcView() }
            }

            Section("播放") {
                Picker("默认清晰度", selection: $quality) {
                    ForEach(qualities, id: \.self) { q in
                        Text(Format.quality(q)).tag(q)
                    }
                }
                Picker("默认倍速", selection: $playbackRate) {
                    Text("0.75×").tag(0.75)
                    Text("1.0×").tag(1.0)
                    Text("1.25×").tag(1.25)
                    Text("1.5×").tag(1.5)
                    Text("2.0×").tag(2.0)
                }
                Toggle("进入详情页自动播放", isOn: $autoplay)
                Text("未登录账号最高 480P，登录后最高 1080P，大会员可解锁 1080P+ / 4K。"
                     + "画质上限由 B 站账号决定，App 不做限制。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("弹幕") {
                Toggle("显示弹幕", isOn: $danmakuEnabled)
                if danmakuEnabled {
                    HStack {
                        Text("不透明度")
                        Slider(value: $danmakuOpacity, in: 0.2...1.0)
                        Text("\(Int(danmakuOpacity * 100))%")
                            .font(.caption.monospacedDigit())
                            .frame(width: 42, alignment: .trailing)
                    }
                    HStack {
                        Text("字号")
                        Slider(value: $danmakuFontSize, in: 12...28, step: 1)
                        Text("\(Int(danmakuFontSize))")
                            .font(.caption.monospacedDigit())
                            .frame(width: 42, alignment: .trailing)
                    }
                    HStack {
                        Text("显示区域")
                        Slider(value: $danmakuArea, in: 0.25...1.0)
                        Text("\(Int(danmakuArea * 100))%")
                            .font(.caption.monospacedDigit())
                            .frame(width: 42, alignment: .trailing)
                    }
                }
            }

            Section("下载") {
                NavigationLink("下载到本机（SnapAny）") { DeviceDownloadView() }
                NavigationLink("离线缓存队列") { OfflineCacheView() }
                Text("「下载」是将 MP4 存到设备文件；「离线缓存」是应用内缓存。"
                     + "两者独立，不伪造登录态、不绕过会员鉴权。")
                    .font(.caption)
                    .foregroundStyle(Theme.textDim)
            }

            Section("存储") {
                Button {
                    ImageCache.shared.clear()
                    URLCache.shared.removeAllCachedResponses()
                    Task { await BiliClient.shared.clearCache() }
                    cacheCleared = true
                } label: {
                    HStack {
                        Text("清除图片与接口缓存")
                        Spacer()
                        if cacheCleared { Image(systemName: "checkmark") }
                    }
                }
            }

            Section {
                LabeledContent("版本",
                    value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0")
                LabeledContent("网络", value: "直连 B 站，无中转服务器")
            }
        }
        .navigationTitle("设置")
    }
}
