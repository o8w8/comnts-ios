import SwiftUI

/// Design tokens from Figma / `web-preview` — single source for colors, radii, sizes.
///
/// iOS 26 Liquid Glass — follow Apple HIG:
/// - Use system `.buttonStyle(.glass)` / `.glassProminent` for buttons
/// - Use `.glassEffect` only for non-button chrome (bars, sheets, capsules)
/// - Wrap sibling glass views in `GlassEffectContainer`
/// - Keep glass on the controls layer; don’t stack glass on glass
///
/// Requires **Xcode 26** / iOS 26 SDK.
enum LiquidGlassStyle {
    // MARK: Radii & sizes

    /// Figma `Radius` for bottom sheets / large surfaces
    static let sheetRadius: CGFloat = 34
    /// Empty compose sheet top radius (Figma Chat-Box)
    static let composeSheetRadius: CGFloat = 24
    /// Figma circular control (close, eye, wand, back)
    static let circleControl: CGFloat = 56
    /// Compact hit target inside side stack
    static let sideItem: CGFloat = 44
    /// Toast corner radius
    static let toastRadius: CGFloat = 18

    // MARK: Colors — Figma tokens

    /// `icon/alpha` — primary glyph on glass
    static let iconAlpha = Color(red: 57 / 255, green: 57 / 255, blue: 57 / 255)
    /// `text/alpha` `#2c2c2c`
    static let textAlpha = Color(red: 44 / 255, green: 44 / 255, blue: 44 / 255)
    /// `text/beta` `#575757`
    static let textBeta = Color(red: 87 / 255, green: 87 / 255, blue: 87 / 255)
    /// Message body `#4b4b4b`
    static let textMessage = Color(red: 75 / 255, green: 75 / 255, blue: 75 / 255)
    /// Timestamp `#6d6d6d`
    static let textTime = Color(red: 109 / 255, green: 109 / 255, blue: 109 / 255)
    /// Placeholder `text/gamma` `#919191`
    static let textGamma = Color(red: 145 / 255, green: 145 / 255, blue: 145 / 255)
    /// Secondary glyph / trash `#8e8e93`
    static let iconSecondary = Color(red: 142 / 255, green: 142 / 255, blue: 147 / 255)
    /// `ios surface/glass/small` fallback fill
    static let glassFill = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255).opacity(0.6)
    /// Dark toast glass `rgba(30, 30, 30, 0.55)`
    static let toastFill = Color(red: 30 / 255, green: 30 / 255, blue: 30 / 255).opacity(0.55)
    /// `primary` / brand green `#1AA73F`
    static let brandGreen = Color(red: 26 / 255, green: 167 / 255, blue: 63 / 255)
    /// `primary/fill/gamma` — soft green chip behind send icon
    static let primaryFillGamma = Color(red: 15 / 255, green: 1, blue: 15 / 255).opacity(0.19)
    /// Pin bubble `#0177DE`
    static let pinBlue = Color(red: 1 / 255, green: 119 / 255, blue: 222 / 255)
    /// Default avatar blue `#016AE1`
    static let avatarBlue = Color(red: 1 / 255, green: 106 / 255, blue: 225 / 255)
    /// Multi-reply unread pin shell
    static let pinCountDark = Color(red: 0.15, green: 0.15, blue: 0.18)
    /// Canvas grid `#f5f5f5`
    static let gridBackground = Color(red: 245 / 255, green: 245 / 255, blue: 245 / 255)
}

extension View {
    /// Native Liquid Glass on iOS 26+; Figma-token material fallback otherwise.
    @ViewBuilder
    func liquidGlass<S: InsettableShape>(
        _ shape: S,
        interactive: Bool = true,
        elevated: Bool = true
    ) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(
                interactive ? .regular.interactive() : .regular,
                in: shape
            )
        } else {
            self.background {
                shape
                    .fill(LiquidGlassStyle.glassFill)
                    .background { shape.fill(.ultraThinMaterial) }
                    .overlay(
                        shape.strokeBorder(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.55),
                                    Color.white.opacity(0.12),
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            ),
                            lineWidth: 0.5
                        )
                    )
                    .shadow(
                        color: elevated ? Color.black.opacity(0.08) : .clear,
                        radius: elevated ? 12 : 0,
                        y: elevated ? 8 : 0
                    )
            }
        }
    }

    /// Dark frosted toast surface matching web `rgba(30,30,30,0.55)`.
    @ViewBuilder
    func darkToastGlass<S: InsettableShape>(_ shape: S) -> some View {
        if #available(iOS 26.0, *) {
            self.glassEffect(.regular.tint(Color.black.opacity(0.55)), in: shape)
        } else {
            self.background {
                shape
                    .fill(LiquidGlassStyle.toastFill)
                    .background { shape.fill(.ultraThinMaterial) }
                    .overlay(
                        shape.strokeBorder(Color.white.opacity(0.2), lineWidth: 0.75)
                    )
                    .shadow(color: .black.opacity(0.22), radius: 16, y: 8)
            }
        }
    }
}

/// Groups sibling glass controls so iOS 26 can sample / morph them together.
struct LiquidGlassGroup<Content: View>: View {
    @ViewBuilder var content: () -> Content

    var body: some View {
        if #available(iOS 26.0, *) {
            GlassEffectContainer {
                content()
            }
        } else {
            content()
        }
    }
}
