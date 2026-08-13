import SwiftUI

struct CommentThreadSheet: View {
    let thread: CommentThread
    @Binding var draft: String
    var isComposingNew: Bool
    var showInvitePicker: Bool
    var collaborators: [Collaborator]
    let onSend: () -> Void
    let onToggleInvite: () -> Void
    let onSelectCollaborator: (Collaborator) -> Void
    let onOpenInviteSheet: () -> Void
    let onDraftChange: () -> Void
    let onDeleteMessage: (UUID) -> Void
    let onDeleteThread: () -> Void

    @FocusState private var isReplyFocused: Bool

    private var canSend: Bool {
        !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private var fieldPrompt: String {
        if showInvitePicker {
            return "@ example@gmail.com"
        }
        return thread.messages.isEmpty ? "Leave a comment" : "Leave a reply"
    }

    private var hasMessages: Bool {
        !thread.messages.isEmpty
    }

    private var mentionHandles: [String] {
        collaborators.map(\.mentionHandle)
    }

    var body: some View {
        VStack(spacing: 0) {
            if showInvitePicker {
                InviteCollaboratePicker(
                    people: collaborators,
                    onSelect: onSelectCollaborator,
                    onOpenInviteSheet: onOpenInviteSheet
                )
                .transition(.move(edge: .bottom).combined(with: .opacity))
            } else if hasMessages {
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(thread.messages) { message in
                            CommentRowView(
                                message: message,
                                onDelete: { onDeleteMessage(message.id) }
                            )
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 12)
                }

                Divider().opacity(0.12)
            }

            replyBar
        }
        .background(Color.white)
        .animation(.easeInOut(duration: 0.22), value: showInvitePicker)
        .task(id: thread.id) {
            try? await Task.sleep(for: .milliseconds(150))
            isReplyFocused = true
        }
    }

    private var replyBar: some View {
        HStack(spacing: 12) {
            MentionComposerField(
                text: $draft,
                placeholder: fieldPrompt,
                knownHandles: mentionHandles,
                isFocused: $isReplyFocused,
                onSubmit: {
                    if canSend { onSend() }
                }
            )
            .onChange(of: draft) { _, _ in
                onDraftChange()
            }

            // Figma 82:7451 — @ stays available next to Send while drafting
            Button(action: onToggleInvite) {
                Image(systemName: "at")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(LiquidGlassStyle.iconSecondary)
                    .frame(width: 36, height: 36)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Invite or mention")

            if canSend {
                Button(action: onSend) {
                    Image("SendFill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 14, height: 16)
                        .frame(width: 36, height: 36)
                        .background(LiquidGlassStyle.primaryFillGamma, in: Circle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Send")
                .transition(.scale.combined(with: .opacity))
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, hasMessages || showInvitePicker ? 12 : 20)
        .padding(.bottom, 28)
        .animation(.easeInOut(duration: 0.15), value: canSend)
    }
}

struct CommentRowView: View {
    let message: CommentMessage
    let onDelete: () -> Void

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(message.author.initial)
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(.white)
                .frame(width: 32, height: 32)
                .background(message.author.avatarColor, in: Circle())
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                HStack(spacing: 6) {
                    Text(message.author.username)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(LiquidGlassStyle.textAlpha)
                    Text(Self.timestamp(message.createdAt))
                        .font(.system(size: 12, weight: .regular))
                        .foregroundStyle(LiquidGlassStyle.textTime)
                }

                Text(Self.attributedBody(message.text))
                    .font(.system(size: 14, weight: .regular))
                    .tracking(-0.14)
                    .lineSpacing(2)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 8)

            Button(role: .destructive, action: onDelete) {
                Image(systemName: "trash")
                    .font(.system(size: 14, weight: .regular))
                    .foregroundStyle(LiquidGlassStyle.iconSecondary)
                    .frame(width: 32, height: 32)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Delete comment")
        }
    }

    private static func attributedBody(_ text: String) -> AttributedString {
        var result = AttributedString(text)
        result.foregroundColor = LiquidGlassStyle.textMessage

        guard let regex = try? NSRegularExpression(pattern: #"@[^\s@]+@[^\s@]+\.[^\s@]+|@[A-Za-z0-9_]+"#) else {
            return result
        }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in regex.matches(in: text, range: nsRange) {
            if let range = Range(match.range, in: result) {
                result[range].foregroundColor = LiquidGlassStyle.pinBlue
            }
        }
        return result
    }

    private static func timestamp(_ date: Date) -> String {
        let calendar = Calendar.current
        let time = date.formatted(date: .omitted, time: .shortened)
        if calendar.isDateInToday(date) {
            return "Today \(time)"
        }
        if calendar.isDateInYesterday(date) {
            return "Yesterday \(time)"
        }
        return date.formatted(date: .abbreviated, time: .shortened)
    }
}

#Preview("Mentions") {
    CommentThreadSheet(
        thread: CommentsViewModel.sampleThreads[0],
        draft: .constant("@Maria_Ra, please tell @"),
        isComposingNew: false,
        showInvitePicker: true,
        collaborators: Collaborator.samples,
        onSend: {},
        onToggleInvite: {},
        onSelectCollaborator: { _ in },
        onOpenInviteSheet: {},
        onDraftChange: {},
        onDeleteMessage: { _ in },
        onDeleteThread: {}
    )
}
