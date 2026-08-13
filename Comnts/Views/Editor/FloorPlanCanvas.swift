import SwiftUI

struct FloorPlanCanvas: View {
    let threads: [CommentThread]
    let showPins: Bool
    let selectedThreadID: UUID?
    let isCommentingMode: Bool
    var hasOpenThread: Bool = false
    let onPinTap: (UUID) -> Void
    let onCanvasTap: (CGPoint) -> Void

    var body: some View {
        GeometryReader { geo in
            ZStack {
                CanvasGridBackground()

                // Figma room group — floor + sofa (same assets as web-preview)
                RoomFurniture()
                    .frame(width: geo.size.width * 0.58, height: geo.size.width * 0.57)
                    .position(x: geo.size.width * 0.5, y: geo.size.height * 0.52)
                    .allowsHitTesting(false)

                if showPins {
                    ForEach(threads) { thread in
                        CommentPinView(
                            label: thread.pinLabel,
                            isUnread: thread.isUnread,
                            usesCountStyle: thread.messages.count > 1,
                            isSelected: thread.id == selectedThreadID,
                            avatarColor: thread.pinAvatarColor
                        )
                        .position(
                            x: thread.position.x * geo.size.width,
                            y: thread.position.y * geo.size.height
                        )
                        .highPriorityGesture(
                            TapGesture().onEnded {
                                onPinTap(thread.id)
                            }
                        )
                        .zIndex(thread.id == selectedThreadID ? 2 : 1)
                    }
                }
            }
            .contentShape(Rectangle())
            .onTapGesture { location in
                // Empty canvas closes an open thread in any mode; new pins only while commenting
                guard isCommentingMode || hasOpenThread else { return }
                let normalized = CGPoint(
                    x: max(0, min(1, location.x / geo.size.width)),
                    y: max(0, min(1, location.y / geo.size.height))
                )
                onCanvasTap(normalized)
            }
        }
    }
}

struct CanvasGridBackground: View {
    var body: some View {
        LiquidGlassStyle.gridBackground
            .overlay {
                Canvas { context, size in
                    let step: CGFloat = 24
                    var path = Path()
                    stride(from: 0, through: size.width, by: step).forEach { x in
                        path.move(to: CGPoint(x: x, y: 0))
                        path.addLine(to: CGPoint(x: x, y: size.height))
                    }
                    stride(from: 0, through: size.height, by: step).forEach { y in
                        path.move(to: CGPoint(x: 0, y: y))
                        path.addLine(to: CGPoint(x: size.width, y: y))
                    }
                    context.stroke(
                        path,
                        with: .color(Color.black.opacity(0.045)),
                        lineWidth: 1
                    )
                }
            }
            .allowsHitTesting(false)
    }
}

struct RoomFurniture: View {
    var body: some View {
        ZStack {
            Image("RoomFloor")
                .resizable()
                .scaledToFit()
                .shadow(color: .black.opacity(0.12), radius: 10, y: 6)

            Image("Sofa")
                .resizable()
                .scaledToFit()
                .frame(width: 160, height: 85)
                .offset(y: 8)
        }
    }
}

#Preview {
    FloorPlanCanvas(
        threads: CommentsViewModel.sampleThreads,
        showPins: true,
        selectedThreadID: nil,
        isCommentingMode: true,
        onPinTap: { _ in },
        onCanvasTap: { _ in }
    )
}
