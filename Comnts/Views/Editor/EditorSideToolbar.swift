import SwiftUI

/// Figma `63:5646` side menu — glass capsule + Figma icon assets (not SF Symbols).
struct EditorSideToolbar: View {
    let unresolvedCount: Int
    let showBadge: Bool
    let onCommentsTap: () -> Void

    private let item: CGFloat = LiquidGlassStyle.sideItem // 44
    private let control: CGFloat = LiquidGlassStyle.circleControl // 56

    var body: some View {
        LiquidGlassGroup {
            VStack(spacing: 12) {
                sideMenu

                // Separate glass control below menu (not inside 63:5646)
                Button { } label: {
                    Image("IconWand")
                        .resizable()
                        .renderingMode(.template)
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: control, height: control)
                        .contentShape(Circle())
                }
                .modifier(GlassButtonModifier())
                .accessibilityLabel("Magic")
            }
        }
    }

    /// Figma menu: p 6, item gap 2, 44×44 hits, badge at (28, 194)
    private var sideMenu: some View {
        VStack(spacing: 2) {
            // 3D — solid green circle (not glass)
            Text("3D")
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(.white)
                .frame(width: item, height: item)
                .background(LiquidGlassStyle.brandGreen, in: Circle())
                .accessibilityLabel("3D view")

            assetButton("IconShare", label: "Share")
            assetButton("IconCamera", label: "Camera")

            Button { } label: {
                Image("IconLayers")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .frame(width: item, height: item)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Layers")

            Button(action: onCommentsTap) {
                Image("IconComment")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundStyle(LiquidGlassStyle.iconAlpha)
                    .frame(width: item, height: item)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Comments")
            .accessibilityValue("\(unresolvedCount) unread")

            Button { } label: {
                Image("IconMore")
                    .resizable()
                    .renderingMode(.template)
                    .scaledToFit()
                    .frame(width: 16, height: 16)
                    // Figma more-h is vertical → rotate to horizontal
                    .rotationEffect(.degrees(-90))
                    .foregroundStyle(LiquidGlassStyle.iconAlpha)
                    .frame(width: item, height: item)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("More")
        }
        .padding(6)
        .frame(width: control)
        .liquidGlass(Capsule())
        .overlay(alignment: .topLeading) {
            if showBadge {
                Text("\(min(unresolvedCount, 9))")
                    .font(.system(size: 9.33, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 16, height: 16)
                    .background(LiquidGlassStyle.brandGreen, in: Circle())
                    .offset(x: 28, y: 194)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    private func assetButton(_ name: String, label: String) -> some View {
        Button { } label: {
            Image(name)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(width: 24, height: 24)
                .foregroundStyle(LiquidGlassStyle.iconAlpha)
                .frame(width: item, height: item)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct EditorBottomTabs: View {
    @Binding var selected: EditorTab

    var body: some View {
        HStack(spacing: 0) {
            ForEach(EditorTab.allCases) { tab in
                Button {
                    selected = tab
                } label: {
                    Label(tab.rawValue, systemImage: tab.systemImage)
                        .labelStyle(TabLabelStyle())
                        .foregroundStyle(
                            selected == tab
                                ? LiquidGlassStyle.iconAlpha
                                : LiquidGlassStyle.textBeta.opacity(0.7)
                        )
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 10)
        .liquidGlass(Capsule())
        .padding(.horizontal, 12)
    }
}

private struct TabLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(spacing: 4) {
            configuration.icon
                .font(.system(size: 18, weight: .medium))
            configuration.title
                .font(.system(size: 10, weight: .semibold))
        }
    }
}

struct UndoRedoControls: View {
    var body: some View {
        LiquidGlassGroup {
            HStack(spacing: 4) {
                Button { } label: {
                    Image(systemName: "arrow.uturn.backward")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Undo")

                Button { } label: {
                    Image(systemName: "arrow.uturn.forward")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: 40, height: 40)
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Redo")
            }
            .padding(4)
            .liquidGlass(Capsule())
        }
    }
}

#Preview("Side menu") {
    ZStack {
        Color(red: 0.96, green: 0.96, blue: 0.95).ignoresSafeArea()
        HStack {
            Spacer()
            EditorSideToolbar(
                unresolvedCount: 1,
                showBadge: true,
                onCommentsTap: {}
            )
            .padding(.trailing, 12)
        }
    }
}
