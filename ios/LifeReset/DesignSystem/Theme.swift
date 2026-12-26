import SwiftUI

enum LRTheme {
    // Warm Wooden Brutalist Colors
    static let canvas       = Color(hex: 0x0F0D0B)
    static let card         = Color(hex: 0x1A1512)
    static let border       = Color(hex: 0x352B23)
    static let accent       = Color(hex: 0xFF6A00)
    static let accentDim    = Color(hex: 0x3A2418)
    static let textPrimary  = Color.white
    static let textSecond   = Color(hex: 0xA89C92)
    static let textDisabled = Color(hex: 0x5A4F46)
    static let tabInactive  = Color(hex: 0x6E6258)
    static let success      = Color(hex: 0x2ECC71)
    static let danger       = Color(hex: 0xE53935)

    // Spacing & Radii
    static let screenPadding: CGFloat = 20
    static let gutter: CGFloat = 16
    static let cardRadius: CGFloat = 14
    static let buttonHeight: CGFloat = 56
    static let pressScale: CGFloat = 0.97

    // Typography
    static func display(_ size: CGFloat = 34) -> Font {
        .system(size: size, weight: .semibold)
    }

    static func title(_ size: CGFloat = 22) -> Font {
        .system(size: size, weight: .semibold)
    }

    static let body = Font.system(size: 15, weight: .regular)
    static let caption = Font.system(size: 12, weight: .medium)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}

struct LRCardModifier: ViewModifier {
    var radius: CGFloat = LRTheme.cardRadius
    var borderColor: Color = LRTheme.border
    var background: Color = LRTheme.card

    func body(content: Content) -> some View {
        content
            .background(background, in: RoundedRectangle(cornerRadius: radius))
            .overlay(
                RoundedRectangle(cornerRadius: radius)
                    .stroke(borderColor, lineWidth: 1.5)
            )
    }
}

extension View {
    func lrCard(radius: CGFloat = LRTheme.cardRadius, border: Color = LRTheme.border, background: Color = LRTheme.card) -> some View {
        modifier(LRCardModifier(radius: radius, borderColor: border, background: background))
    }

    func lrCaptionStyle() -> some View {
        self
            .font(LRTheme.caption)
            .textCase(.uppercase)
            .tracking(0.5)
            .foregroundStyle(LRTheme.textSecond)
    }
}
