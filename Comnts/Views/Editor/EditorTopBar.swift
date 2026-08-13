import SwiftUI

struct EditorTopBar: View {
    let onClose: () -> Void

    private let control = LiquidGlassStyle.circleControl

    var body: some View {
        LiquidGlassGroup {
            HStack(spacing: 12) {
                Button(action: onClose) {
                    Image(systemName: "xmark")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: control, height: control)
                        .contentShape(Circle())
                }
                .modifier(GlassButtonModifier())
                .accessibilityLabel("Close")

                Label("Ask anything", systemImage: "sparkles")
                    .labelStyle(AskAnythingLabelStyle())
                    .font(.system(size: 15, weight: .regular))
                    .foregroundStyle(LiquidGlassStyle.textBeta)
                    .padding(.horizontal, 16)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .liquidGlass(Capsule())
            }
        }
    }
}

private struct AskAnythingLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 10) {
            configuration.icon
                .font(.system(size: 18, weight: .medium))
            configuration.title
            Spacer(minLength: 0)
        }
    }
}

struct CommentingModeTopBar: View {
    let commentsVisible: Bool
    var pillTitle: String = "Tap to leave a comment"
    var isExpanded: Bool = false
    let onBack: () -> Void
    let onToggleVisibility: () -> Void

    private let control = LiquidGlassStyle.circleControl

    var body: some View {
        LiquidGlassGroup {
            HStack(spacing: 12) {
                Button(action: onBack) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: control, height: control)
                        .contentShape(Circle())
                }
                .modifier(GlassButtonModifier())
                .accessibilityLabel("Back")

                Label(pillTitle, systemImage: "bubble.left")
                    .labelStyle(CommentPillLabelStyle(isExpanded: isExpanded))
                    .font(.system(size: isExpanded ? 14 : 15, weight: .regular))
                    .foregroundStyle(LiquidGlassStyle.textBeta)
                    .lineLimit(1)
                    .padding(.horizontal, isExpanded ? 20 : 16)
                    .frame(
                        maxWidth: .infinity,
                        minHeight: isExpanded ? control : 48,
                        alignment: .leading
                    )
                    .liquidGlass(Capsule())

                if commentsVisible {
                    Button(action: onToggleVisibility) {
                        Image(systemName: "eye")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(LiquidGlassStyle.iconAlpha)
                            .frame(width: control, height: control)
                            .contentShape(Circle())
                    }
                    .modifier(GlassButtonModifier())
                    .accessibilityLabel("Hide comments")
                } else {
                    // Dark control — reminds users comments are hidden on the canvas
                    Button(action: onToggleVisibility) {
                        Image(systemName: "eye.slash")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: control, height: control)
                            .background(Color(red: 30 / 255, green: 30 / 255, blue: 30 / 255), in: Circle())
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Show comments")
                }
            }
        }
    }
}

private struct CommentPillLabelStyle: LabelStyle {
    var isExpanded: Bool

    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: isExpanded ? 12 : 10) {
            configuration.icon
                .font(.system(size: isExpanded ? 20 : 16, weight: .medium))
                .opacity(isExpanded ? 1 : 0.85)
            configuration.title
            Spacer(minLength: 0)
        }
    }
}

struct CircleIconButton: View {
    let systemName: String
    var accessibilityLabel: String?
    let action: () -> Void

    private let control = LiquidGlassStyle.circleControl

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(LiquidGlassStyle.iconAlpha)
                .frame(width: control, height: control)
                .contentShape(Circle())
        }
        .modifier(GlassButtonModifier())
        .accessibilityLabel(accessibilityLabel ?? systemName)
    }
}

/// System Liquid Glass button (HIG: prefer `.glass` over hand-rolled effects).
struct GlassButtonModifier: ViewModifier {
    func body(content: Content) -> some View {
        if #available(iOS 26.0, *) {
            content
                .buttonStyle(.glass)
                .buttonBorderShape(.circle)
                .controlSize(.large)
        } else {
            content
                .buttonStyle(.plain)
                .liquidGlass(Circle())
        }
    }
}
