import SwiftUI

/// 截图里的未登录占位：图标 + 标题 + 说明 + 登录按钮。
/// 纯深色背景，没有任何渐变 / 模糊彩色壁纸。
struct EmptyStateView: View {
    let onLogin: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: "person.crop.circle")
                .font(.system(size: 56, weight: .light))
                .foregroundStyle(Theme.textDim)
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "exclamationmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(Theme.textDim)
                        .offset(x: 6, y: 2)
                }

            Text("登录后使用此功能")
                .font(.title3.weight(.bold))

            Text("登录 B 站账号后查看推荐、热门和直播")
                .font(.subheadline)
                .foregroundStyle(Theme.textDim)
                .multilineTextAlignment(.center)

            Button {
                onLogin()
            } label: {
                Text("登录")
                    .font(.subheadline.weight(.semibold))
                    .padding(.horizontal, 26)
                    .padding(.vertical, 9)
            }
            .buttonStyle(.borderedProminent)
            .tint(Theme.pink)
            .padding(.top, 6)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Theme.bg)
    }
}
