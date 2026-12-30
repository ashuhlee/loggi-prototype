import SwiftUI

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double(hex >> 16 & 255) / 255,
            green: Double(hex >> 8 & 255) / 255,
            blue: Double(hex & 255) / 255
        )
    }

    // Text
    static let ink = Color(hex: 0x2b2a42)
    static let softInk = Color(hex: 0x625d70)
    static let loader = Color(hex: 0xbbb9c2)
    static let barInk = Color(hex: 0x1a1a1a)
    static let link = Color(hex: 0x4a4794)

    // Brand
    static let brandPink = Color(hex: 0xffc2f0)
    static let brandLime = Color(hex: 0xd1f991)
    static let brandLilac = Color(hex: 0xc2c7ff)
    static let brandNavy = Color(hex: 0x36365c)
    static let glassPink = Color(hex: 0xffb6ed)
    static let glassNavy = Color(hex: 0x4c4c76)

    // Tiles
    static let tileBlue = Color(hex: 0xc0f4ff)
    static let tileLime = Color(hex: 0xd4f79c)
    static let tilePeach = Color(hex: 0xffe2bc)

    // Surfaces
    static let surface = Color(hex: 0xf7f7f8)
    static let paleSheet = Color(hex: 0xf7f5f9)
    static let picked = Color(hex: 0xeceaef)
    static let quiet = Color(hex: 0x36365c).opacity(0.08)
    static let hairline = Color(hex: 0x36365c).opacity(0.12)
}

/// Shrinks a button a little while it's pressed.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.96 : 1)
            .animation(.snappy(duration: 0.2), value: configuration.isPressed)
    }
}

/// Like .plain, but keeps its own colors when it's disabled, and doesn't fade back in after a press.
struct SolidStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
            .animation(nil, value: configuration.isPressed)
    }
}

extension View {
    /// A gray pill, like the meal and time buttons.
    func quietPill(_ color: Color = .quiet) -> some View {
        padding(.horizontal, 14)
            .frame(height: 44)
            .background(color, in: .capsule)
    }
}
