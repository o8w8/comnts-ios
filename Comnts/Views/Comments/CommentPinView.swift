import SwiftUI

struct CommentPinView: View {
    let label: String
    var isUnread: Bool = true
    var usesCountStyle: Bool = false
    var isSelected: Bool = false
    /// Author avatar color (matches reply row). Ignored when `usesCountStyle`.
    var avatarColor: Color = LiquidGlassStyle.avatarBlue

    /// Outer speech-bubble shell (Figma Bubble 32pt)
    private var shellColor: Color {
        if usesCountStyle && isUnread { return LiquidGlassStyle.pinCountDark }
        return isUnread ? LiquidGlassStyle.pinBlue : .white
    }

    /// Inner avatar (Figma Avatar 26pt)
    private var resolvedAvatarColor: Color {
        if usesCountStyle { return LiquidGlassStyle.pinCountDark }
        return avatarColor
    }

    var body: some View {
        ZStack {
            // Outer bubble + tip — Figma drop-shadow(0 4 4 #00000029)
            ZStack(alignment: .bottomLeading) {
                CommentPinTip()
                    .fill(shellColor)
                    .frame(width: 18, height: 18)
                    .offset(x: 0, y: 2)

                Circle()
                    .fill(shellColor)
                    .frame(width: 32, height: 32)
            }
            // Neutral black shadow only — no colored glow
            .shadow(color: .black.opacity(0.16), radius: 4, y: 4)

            // Inner avatar with letter (26pt, inset 3)
            Text(label)
                .font(.system(size: 14, weight: .bold))
                .tracking(-0.14)
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(resolvedAvatarColor, in: Circle())
                .accessibilityHidden(true)
        }
        .frame(width: 32, height: 34)
        .scaleEffect(isSelected ? 1.18 : 1.0)
        .animation(.spring(response: 0.28, dampingFraction: 0.72), value: isSelected)
        .contentShape(Rectangle())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

/// Matches Figma Bubble tip path used by pin-buble.
struct CommentPinTip: Shape {
    func path(in rect: CGRect) -> Path {
        let s = min(rect.width, rect.height) / 17.6265
        var path = Path()
        path.move(to: CGPoint(x: 4.12654 * s, y: 0))
        path.addLine(to: CGPoint(x: 17.6265 * s, y: 13.5 * s))
        path.addLine(to: CGPoint(x: 1.24345 * s, y: 17.5958 * s))
        path.closeSubpath()
        return path
    }
}

#Preview {
    HStack(spacing: 24) {
        CommentPinView(label: "O", isUnread: true, avatarColor: CommentAuthor.olya.avatarColor)
        CommentPinView(label: "M", isUnread: false, avatarColor: CommentAuthor.mira.avatarColor)
        CommentPinView(label: "2", isUnread: true, usesCountStyle: true, isSelected: true)
    }
    .padding()
    .background(Color.gray.opacity(0.2))
}
