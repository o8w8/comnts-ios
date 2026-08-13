import SwiftUI

struct CommentsHiddenToast: View {
    let onDismiss: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text("Comments are hidden from the editing canvas. Now you can only view them in commenting mode.")
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(.white)
                .lineSpacing(2)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)

            Button(action: onDismiss) {
                Image(systemName: "xmark")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.8))
                    .frame(width: 24, height: 24)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Dismiss")
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .darkToastGlass(
            RoundedRectangle(cornerRadius: LiquidGlassStyle.toastRadius, style: .continuous)
        )
    }
}

#Preview {
    ZStack {
        Color.gray.opacity(0.3).ignoresSafeArea()
        CommentsHiddenToast(onDismiss: {})
            .padding(.horizontal, 16)
    }
}
