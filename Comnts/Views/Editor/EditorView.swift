import SwiftUI

struct EditorView: View {
    @State private var viewModel = CommentsViewModel()

    private var isSheetOpen: Bool {
        viewModel.selectedThreadID != nil
    }

    /// Focused comment UI chrome (top bar) — commenting mode only, not while sheet is open
    private var showsCommentChrome: Bool {
        viewModel.mode == .commenting && !isSheetOpen
    }

    /// Hide all editor chrome while a thread sheet is open
    private var hidesEditorChrome: Bool {
        isSheetOpen || viewModel.mode == .commenting
    }

    var body: some View {
        GeometryReader { geo in
            let sheetMaxHeight = geo.size.height * 0.48

            ZStack {
                FloorPlanCanvas(
                    threads: viewModel.threads,
                    showPins: viewModel.shouldShowPins,
                    selectedThreadID: viewModel.selectedThreadID,
                    isCommentingMode: viewModel.mode == .commenting,
                    hasOpenThread: isSheetOpen,
                    onPinTap: { id in
                        viewModel.selectThread(id)
                    },
                    onCanvasTap: { point in
                        viewModel.canvasTapped(at: point)
                    }
                )
                .ignoresSafeArea()

                VStack(spacing: 0) {
                    topChrome
                        .padding(.horizontal, 12)
                        .padding(.top, 8)

                    Spacer()

                    // Bottom tabs only in plain editing (no open thread)
                    if viewModel.mode == .editing && !isSheetOpen {
                        bottomChrome
                    }
                }
                .zIndex(40)

                // Side toolbar only in plain editing (hidden while a comment is open)
                if viewModel.mode == .editing && !isSheetOpen {
                    HStack(alignment: .top) {
                        Spacer()
                        EditorSideToolbar(
                            unresolvedCount: viewModel.unresolvedThreadCount,
                            showBadge: viewModel.showCommentBadge,
                            onCommentsTap: {
                                viewModel.enterCommentingMode()
                            }
                        )
                        .padding(.trailing, 12)
                        .padding(.top, 72)
                    }
                    .zIndex(50)
                }

                if viewModel.showHiddenToast {
                    VStack {
                        Spacer()
                        CommentsHiddenToast {
                            viewModel.dismissHiddenToast()
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, viewModel.mode == .editing && !isSheetOpen ? 100 : 40)
                    }
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(20)
                }

                if let threadID = viewModel.selectedThreadID {
                    let isComposeOnly = viewModel.threads
                        .first(where: { $0.id == threadID })?
                        .messages.isEmpty == true
                        && !viewModel.showInvitePicker
                    let topRadius = isComposeOnly
                        ? LiquidGlassStyle.composeSheetRadius
                        : (viewModel.showInvitePicker ? 16 : LiquidGlassStyle.sheetRadius)
                    let sheetShape = UnevenRoundedRectangle(
                        topLeadingRadius: topRadius,
                        bottomLeadingRadius: 0,
                        bottomTrailingRadius: 0,
                        topTrailingRadius: topRadius,
                        style: .continuous
                    )

                    VStack(spacing: 0) {
                        Spacer(minLength: 0)

                        VStack(spacing: 0) {
                            // Figma 78:6717 Chat-Box — no grabber on empty compose / invite picker
                            if !isComposeOnly && !viewModel.showInvitePicker {
                                Capsule()
                                    .fill(Color.black.opacity(0.18))
                                    .frame(width: 36, height: 5)
                                    .padding(.top, 10)
                                    .padding(.bottom, 6)
                            }

                            CommentThreadSheetHost(
                                threadID: threadID,
                                viewModel: viewModel
                            )
                        }
                        .frame(maxWidth: .infinity)
                        .frame(maxHeight: isComposeOnly ? nil : sheetMaxHeight)
                        .fixedSize(horizontal: false, vertical: isComposeOnly)
                        // Figma Chat-Box — bottom-flush solid white (not floating card)
                        .background(Color.white)
                        .clipShape(sheetShape)
                    }
                    // Only ignore home-indicator container — keep keyboard safe area
                    // so the sheet lifts when the software keyboard appears.
                    .ignoresSafeArea(.container, edges: .bottom)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .zIndex(30)
                }

                if viewModel.showInviteCollaborateSheet {
                    ZStack(alignment: .bottom) {
                        Color(red: 57 / 255, green: 57 / 255, blue: 57 / 255)
                            .opacity(0.23)
                            .ignoresSafeArea()
                            .onTapGesture {
                                viewModel.dismissInviteCollaborateSheet()
                            }

                        InviteCollaborateSheet(
                            email: $viewModel.inviteEmailDraft,
                            role: $viewModel.inviteAccessRole,
                            step: viewModel.inviteSheetStep,
                            onClose: { viewModel.dismissInviteCollaborateSheet() },
                            onBack: { viewModel.inviteSheetBackTapped() },
                            onSendInvite: { viewModel.sendInviteEmail() },
                            onContinue: { viewModel.finishInviteSuccess() }
                        )
                        .frame(maxHeight: geo.size.height * 0.78)
                        .ignoresSafeArea(.container, edges: .bottom)
                    }
                    .transition(.opacity)
                    .zIndex(80)
                }
            }
        }
        .animation(.easeInOut(duration: 0.25), value: viewModel.mode)
        .animation(.easeInOut(duration: 0.25), value: viewModel.shouldShowPins)
        .animation(.easeInOut(duration: 0.25), value: viewModel.showHiddenToast)
        .animation(.easeInOut(duration: 0.28), value: viewModel.selectedThreadID)
        .animation(.easeInOut(duration: 0.22), value: viewModel.showInvitePicker)
        .animation(.easeInOut(duration: 0.28), value: viewModel.showInviteCollaborateSheet)
    }

    @ViewBuilder
    private var topChrome: some View {
        if isSheetOpen {
            // Opening a comment: no top chrome at all
            EmptyView()
        } else if showsCommentChrome {
            CommentingModeTopBar(
                commentsVisible: viewModel.commentsVisibleOnCanvas,
                pillTitle: "Tap to leave a comment",
                isExpanded: true,
                onBack: { viewModel.exitCommentingMode() },
                onToggleVisibility: { viewModel.toggleCommentsVisibility() }
            )
        } else {
            EditorTopBar(onClose: {})
        }
    }

    private var bottomChrome: some View {
        VStack(spacing: 12) {
            HStack {
                Spacer()
                UndoRedoControls()
                    .padding(.trailing, 72)
            }

            EditorBottomTabs(selected: $viewModel.selectedTab)
        }
        .padding(.bottom, 8)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

/// Keeps the sheet subscribed to live thread updates from the view model.
private struct CommentThreadSheetHost: View {
    let threadID: UUID
    @Bindable var viewModel: CommentsViewModel

    var body: some View {
        if let thread = viewModel.threads.first(where: { $0.id == threadID }) {
            CommentThreadSheet(
                thread: thread,
                draft: $viewModel.replyDraft,
                isComposingNew: viewModel.isPlacingComment && thread.messages.isEmpty,
                showInvitePicker: viewModel.showInvitePicker,
                collaborators: viewModel.filteredCollaborators,
                onSend: { viewModel.sendReply() },
                onToggleInvite: { viewModel.toggleInvitePicker() },
                onSelectCollaborator: { viewModel.insertMention($0) },
                onOpenInviteSheet: { viewModel.openInviteCollaborateSheet() },
                onDraftChange: { viewModel.draftDidChange() },
                onDeleteMessage: { messageID in
                    viewModel.deleteMessage(messageID, in: threadID)
                },
                onDeleteThread: {
                    viewModel.deleteSelectedThread()
                }
            )
        } else {
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
    }
}

#Preview {
    EditorView()
}
