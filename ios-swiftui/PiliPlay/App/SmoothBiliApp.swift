import SwiftUI
import AVFoundation

@main
struct PiliPlayApp: App {
    @StateObject private var credentials = CredentialStore.shared
    @AppStorage("piliplay.appearance") private var appearance = 0

    init() {
        // 允许后台继续播放、锁屏控制、以及静音键下仍出声
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .moviePlayback, options: [.allowAirPlay])
            try session.setActive(true)
        } catch {
            print("[PiliPlay] AVAudioSession: \(error.localizedDescription)")
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(credentials)
                .preferredColorScheme(appearance == 1 ? .light : appearance == 2 ? .dark : nil)
        }
    }
}
