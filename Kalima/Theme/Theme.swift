import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255)
    }
}

/// Kalima palette (cocoa). Keep names identical to the Sketch Color Variables.
enum Theme {
    static let background = Color(hex: 0x16110E)
    static let surface    = Color(hex: 0x211915)
    static let surface2   = Color(hex: 0x2B211C)
    static let border     = Color(hex: 0x40322A)
    static let text       = Color(hex: 0xF1F5F4)
    static let text2      = Color(hex: 0xA3B3B1)
    static let mint       = Color(hex: 0xD9AE97)
    static let coral      = Color(hex: 0xF08F72)
    static let sun        = Color(hex: 0xF6C453)
    static let sunSoft    = Color(hex: 0x2E2A1A)
    static let danger     = Color(hex: 0xFF7B6E)
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.title3.bold())
            .foregroundStyle(Theme.background)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(Theme.coral, in: Capsule())
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

struct CardModifier: ViewModifier {
    func body(content: Content) -> some View {
        content
            .padding(16)
            .background(Theme.surface, in: RoundedRectangle(cornerRadius: 24))
            .overlay(RoundedRectangle(cornerRadius: 24).stroke(Theme.border, lineWidth: 1))
    }
}
extension View { func card() -> some View { modifier(CardModifier()) } }
