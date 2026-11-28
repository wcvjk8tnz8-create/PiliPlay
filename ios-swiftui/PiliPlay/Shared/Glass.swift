import SwiftUI

/// 五个主 tab —— 与截图一致：首页 / 动态 / 历史记录 / 我的 / 搜寻
enum AppTab: Int, CaseIterable, Identifiable {
    case home = 0, dynamic, history, mine, search

    var id: Int { rawValue }

    var title: String {
        switch self {
        case .home: return "首页"
        case .dynamic: return "动态"
        case .history: return "历史记录"
        case .mine: return "我的"
        case .search: return "搜索"
        }
    }

    var icon: String {
        switch self {
        case .home: return "house.fill"
        case .dynamic: return "windmill"
        case .history: return "clock.arrow.circlepath"
        case .mine: return "person.crop.circle"
        case .search: return "magnifyingglass"
        }
    }
}

/// 截图的两种导航形态：左侧边栏 / 顶部胶囊标签栏
enum NavLayout: String {
    case sidebar
    case capsule
}

// MARK: - Liquid Glass 观感
//
// 说明：CI 的 macOS-15 runner 自带 Xcode 16 / iOS 18 SDK，没有 iOS 26 的
// `.glassEffect(...)`。这里用 `.ultraThinMaterial` + 半透明高亮 + 细描边 +
// 柔和阴影还原 Liquid Glass 的「玻璃胶囊 / 折射高光 / 悬浮」观感，
// 部署目标仍是 iOS 17，不引入不可用符号。
// 用户明确要求：**不要参考截图的彩色渐变背景**，所以底色一律为纯深色。

private struct GlassPillModifier: ViewModifier {
    let selected: Bool

    @ViewBuilder private var fill: some View {
        if selected {
            Capsule().fill(Theme.pink.opacity(0.24))
        } else {
            Capsule().fill(.ultraThinMaterial)
        }
    }

    func body(content: Content) -> some View {
        content
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(fill)
            .overlay(
                Capsule().strokeBorder(
                    Color.white.opacity(selected ? 0.34 : 0.10),
                    lineWidth: 1
                )
            )
            .shadow(
                color: Color.black.opacity(selected ? 0.22 : 0.10),
                radius: selected ? 10 : 6,
                y: 3
            )
            .foregroundStyle(selected ? Theme.pink : Color.primary)
    }
}

private struct GlassChipModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(.ultraThinMaterial)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .strokeBorder(Color.white.opacity(0.14), lineWidth: 1)
            )
    }
}

extension View {
    func glassPill(selected: Bool) -> some View {
        modifier(GlassPillModifier(selected: selected))
    }

    func glassChip() -> some View {
        modifier(GlassChipModifier())
    }
}

/// 顶部胶囊标签栏（截图形态二）
struct GlassTabBar: View {
    @Binding var tab: AppTab
    @Binding var layout: NavLayout

    var body: some View {
        HStack(spacing: 4) {
            Button {
                layout = layout == .sidebar ? .capsule : .sidebar
            } label: {
                Image(systemName: layout == .sidebar ? "sidebar.left" : "rectangle.on.rectangle")
                    .font(.system(size: 15, weight: .semibold))
                    .frame(width: 34, height: 30)
            }
            .buttonStyle(.plain)
            .glassChip()
            .accessibilityLabel("切换导航布局")

            Divider().frame(height: 20).opacity(0.35)

            ForEach(AppTab.allCases) { t in
                Button {
                    tab = t
                } label: {
                    Text(t.title)
                        .font(.subheadline.weight(tab == t ? .semibold : .regular))
                        .lineLimit(1)
                }
                .buttonStyle(.plain)
                .glassPill(selected: tab == t)
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Capsule().fill(.ultraThinMaterial))
        .overlay(Capsule().strokeBorder(Color.white.opacity(0.16), lineWidth: 1))
        .shadow(color: Color.black.opacity(0.35), radius: 18, y: 6)
    }
}

/// 左侧边栏（截图形态一）
struct GlassSidebar: View {
    @Binding var tab: AppTab
    @Binding var layout: NavLayout

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 10) {
                Image(systemName: "play.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Theme.pink)
                Text(Theme.appName)
                    .font(.headline.weight(.bold))
                Spacer()
                Button {
                    layout = layout == .sidebar ? .capsule : .sidebar
                } label: {
                    Image(systemName: "rectangle.on.rectangle")
                        .font(.system(size: 14, weight: .semibold))
                        .frame(width: 32, height: 30)
                }
                .buttonStyle(.plain)
                .glassChip()
                .accessibilityLabel("切换导航布局")
            }
            .padding(.bottom, 10)

            ForEach(AppTab.allCases) { t in
                Button {
                    tab = t
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: t.icon)
                            .frame(width: 22)
                        Text(t.title)
                        Spacer(minLength: 0)
                    }
                    .font(.body.weight(tab == t ? .semibold : .regular))
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
                .glassPill(selected: tab == t)
            }

            Spacer(minLength: 0)

            Text("无广告 · 不追踪 · 非盈利")
                .font(.caption2)
                .foregroundStyle(Theme.textFaint)
        }
        .padding(16)
        .background(Theme.bg)
    }
}
