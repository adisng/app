import SwiftUI
import UIKit

enum LRHaptics {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .medium) {
        UIImpactFeedbackGenerator(style: style).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}

struct LRPrimaryButtonStyle: ButtonStyle {
    var background: Color = LRTheme.accent
    var foreground: Color = .white

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 16, weight: .semibold))
            .foregroundStyle(foreground)
            .frame(maxWidth: .infinity)
            .frame(height: LRTheme.buttonHeight)
            .background(background, in: RoundedRectangle(cornerRadius: LRTheme.cardRadius))
            .scaleEffect(configuration.isPressed ? LRTheme.pressScale : 1.0)
            .animation(.easeOut(duration: 0.2), value: configuration.isPressed)
    }
}

struct LRSkeletonBlock: View {
    var height: CGFloat = 16
    var radius: CGFloat = 8
    @State private var pulse = false

    var body: some View {
        RoundedRectangle(cornerRadius: radius)
            .fill(LRTheme.border)
            .frame(height: height)
            .opacity(pulse ? 0.45 : 0.9)
            .animation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true), value: pulse)
            .onAppear { pulse = true }
    }
}

enum LRTab: Int, CaseIterable, Identifiable {
    case today
    case journey
    case progress
    case couple
    case tools

    var id: Int { rawValue }

    var icon: String {
        switch self {
        case .today:    return "flame.fill"
        case .journey:  return "point.topleft.down.curvedto.point.bottomright.up.fill"
        case .progress: return "chart.bar.fill"
        case .couple:   return "heart.text.square.fill"
        case .tools:    return "square.grid.2x2.fill"
        }
    }

    var accessibilityLabel: String {
        switch self {
        case .today:    return "Today"
        case .journey:  return "Journey"
        case .progress: return "Progress"
        case .couple:   return "Us and Chat"
        case .tools:    return "Tools"
        }
    }
}

struct LRFloatingTabBar: View {
    @Binding var selectedTab: LRTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(LRTab.allCases) { tab in
                Button {
                    guard selectedTab != tab else { return }
                    LRHaptics.impact(.light)
                    withAnimation(.easeOut(duration: 0.2)) {
                        selectedTab = tab
                    }
                } label: {
                    Image(systemName: tab.icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(selectedTab == tab ? LRTheme.accent : LRTheme.tabInactive)
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .contentShape(Rectangle())
                }
                .accessibilityLabel(tab.accessibilityLabel)
                .accessibilityAddTraits(selectedTab == tab ? .isSelected : [])
            }
        }
        .padding(.horizontal, 12)
        .background(.ultraThinMaterial, in: Capsule())
        .overlay(Capsule().stroke(LRTheme.border, lineWidth: 1))
        .padding(.horizontal, LRTheme.screenPadding)
        .padding(.bottom, 10)
    }
}
