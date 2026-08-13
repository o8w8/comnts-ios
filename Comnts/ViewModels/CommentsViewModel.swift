import SwiftUI
import Observation

@Observable
final class CommentsViewModel {
    var mode: EditorMode = .editing
    /// When false, pins are hidden on the editing canvas (still visible in commenting mode).
    var commentsVisibleOnCanvas: Bool = true
    var threads: [CommentThread]
    var selectedThreadID: UUID?
    var replyDraft: String = ""
    var showHiddenToast: Bool = false
    var selectedTab: EditorTab = .interior
    var isPlacingComment: Bool = false
    /// Figma 82:7379 — invite / @mention picker above the reply bar
    var showInvitePicker: Bool = false
    /// Figma 121:12397 — Invite by email bottom sheet
    var showInviteCollaborateSheet: Bool = false
    var inviteEmailDraft: String = ""
    var inviteAccessRole: InviteAccessRole = .viewer
    var inviteSheetStep: InviteCollaborateStep = .form
    var invitedEmails: [Collaborator] = []
    var collaborators: [Collaborator] = Collaborator.samples

    var allPickerPeople: [Collaborator] {
        collaborators + invitedEmails
    }

    private var toastHideTask: Task<Void, Never>?

    var selectedThread: CommentThread? {
        guard let selectedThreadID else { return nil }
        return threads.first { $0.id == selectedThreadID }
    }

    var unresolvedThreadCount: Int {
        threads.filter { $0.isUnread && !$0.messages.isEmpty }.count
    }

    var shouldShowPins: Bool {
        switch mode {
        case .commenting:
            return true
        case .editing:
            return commentsVisibleOnCanvas
        }
    }

    var showCommentBadge: Bool {
        // Badge stays visible even when pins are hidden on the canvas —
        // users still need to know about new comments.
        mode == .editing && unresolvedThreadCount > 0
    }

    init(threads: [CommentThread] = CommentsViewModel.sampleThreads) {
        self.threads = threads
    }

    // MARK: - Mode

    func enterCommentingMode() {
        mode = .commenting
        selectedThreadID = nil
        replyDraft = ""
        isPlacingComment = false
        showInvitePicker = false
        showInviteCollaborateSheet = false
    }

    func exitCommentingMode() {
        mode = .editing
        selectedThreadID = nil
        replyDraft = ""
        isPlacingComment = false
        showInvitePicker = false
        showInviteCollaborateSheet = false
        removeEmptyThreads()
    }

    func toggleCommentsVisibility() {
        commentsVisibleOnCanvas.toggle()
        if !commentsVisibleOnCanvas {
            presentHiddenToast()
        } else {
            dismissHiddenToast()
        }
    }

    // MARK: - Threads

    func selectThread(_ id: UUID) {
        if let index = threads.firstIndex(where: { $0.id == id }) {
            threads[index].isUnread = false
        }
        selectedThreadID = id
        replyDraft = ""
        isPlacingComment = false
        showInvitePicker = false
        showInviteCollaborateSheet = false
    }

    func deselectThread() {
        selectedThreadID = nil
        replyDraft = ""
        isPlacingComment = false
        showInvitePicker = false
        showInviteCollaborateSheet = false
        removeEmptyThreads()
    }

    private func removeEmptyThreads() {
        threads.removeAll { $0.messages.isEmpty }
    }

    func canvasTapped(at normalizedPoint: CGPoint) {
        // Tap empty canvas closes the open comment sheet (any mode)
        if selectedThreadID != nil {
            deselectThread()
            return
        }

        guard mode == .commenting else { return }

        // Start a new empty thread at tap location and open the composer.
        let thread = CommentThread(
            position: normalizedPoint,
            messages: [],
            isUnread: true
        )
        threads.append(thread)
        selectedThreadID = thread.id
        isPlacingComment = true
        replyDraft = ""
        showInvitePicker = false
    }

    func sendReply() {
        let trimmed = replyDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, let id = selectedThreadID,
              let index = threads.firstIndex(where: { $0.id == id }) else { return }

        let message = CommentMessage(
            author: .current,
            text: trimmed,
            createdAt: .now
        )
        threads[index].messages.append(message)
        replyDraft = ""
        isPlacingComment = false
        showInvitePicker = false
    }

    // MARK: - Invite / @mention (Figma 82:7379 / 121:12397)

    func openInviteCollaborateSheet() {
        inviteEmailDraft = ""
        inviteAccessRole = .viewer
        inviteSheetStep = .form
        showInvitePicker = false
        showInviteCollaborateSheet = true
    }

    func dismissInviteCollaborateSheet() {
        showInviteCollaborateSheet = false
        inviteSheetStep = .form
    }

    func inviteSheetBackTapped() {
        if inviteSheetStep == .success {
            inviteSheetStep = .form
        } else {
            dismissInviteCollaborateSheet()
        }
    }

    func sendInviteEmail() {
        let trimmed = inviteEmailDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidEmail(trimmed) else { return }
        inviteEmailDraft = trimmed
        rememberInvitedEmail(trimmed)
        inviteSheetStep = .success
    }

    func finishInviteSuccess() {
        let trimmed = inviteEmailDraft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard isValidEmail(trimmed) else {
            dismissInviteCollaborateSheet()
            return
        }

        let mention = "@" + trimmed
        if !replyDraft.contains(mention) {
            if replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                replyDraft = mention
            } else {
                replyDraft = replyDraft.trimmingCharacters(in: .whitespaces) + " " + mention
            }
        }
        replyDraft = replyDraft.trimmingCharacters(in: .whitespaces) + " @"
        showInvitePicker = true
        dismissInviteCollaborateSheet()
    }

    private func rememberInvitedEmail(_ email: String) {
        let lower = email.lowercased()
        guard !invitedEmails.contains(where: { ($0.email ?? $0.displayName).lowercased() == lower }) else {
            return
        }
        invitedEmails.append(Collaborator.fromInvitedEmail(email))
    }

    private func isValidEmail(_ value: String) -> Bool {
        value.range(of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#, options: .regularExpression) != nil
    }

    func toggleInvitePicker() {
        if showInvitePicker && activeMentionQuery == nil {
            showInvitePicker = false
        } else {
            beginMentionToken()
        }
    }

    func insertMention(_ person: Collaborator) {
        let handle = person.mentionHandle
        if let range = replyDraft.range(of: #"(?:^|[\s,])@[^\s]*$"#, options: .regularExpression) {
            replyDraft.replaceSubrange(range, with: handle + ", ")
        } else if replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            replyDraft = handle + ", "
        } else {
            replyDraft += (replyDraft.hasSuffix(" ") ? "" : " ") + handle + ", "
        }
        showInvitePicker = false
    }

    /// Active query after the trailing `@` (nil if not mentioning or token is a complete email).
    var activeMentionQuery: String? {
        guard let match = replyDraft.range(of: #"(?:^|[\s,])@([^\s]*)$"#, options: .regularExpression) else {
            return nil
        }
        let token = String(replyDraft[match]).replacingOccurrences(of: #"^[\s,]+"#, with: "", options: .regularExpression)
        let query = String(token.dropFirst())
        if isValidEmail(query) { return nil }
        return query.lowercased()
    }

    var filteredCollaborators: [Collaborator] {
        guard let q = activeMentionQuery else { return allPickerPeople }
        if q.isEmpty { return allPickerPeople }
        return allPickerPeople.filter { person in
            let name = person.displayName.lowercased().replacingOccurrences(of: " ", with: "_")
            let handle = person.mentionHandle.dropFirst().lowercased()
            let email = (person.email ?? person.displayName).lowercased()
            return name.contains(q) || handle.contains(q) || email.contains(q)
        }
    }

    /// Show picker only while an incomplete `@…` token is at the end.
    func draftDidChange() {
        showInvitePicker = activeMentionQuery != nil
    }

    func beginMentionToken() {
        if activeMentionQuery != nil {
            showInvitePicker = true
            return
        }
        if replyDraft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            replyDraft = "@"
        } else if replyDraft.last?.isWhitespace == true {
            replyDraft += "@"
        } else {
            replyDraft += " @"
        }
        showInvitePicker = true
    }

    func deleteMessage(_ messageID: UUID, in threadID: UUID) {
        guard let threadIndex = threads.firstIndex(where: { $0.id == threadID }) else { return }
        threads[threadIndex].messages.removeAll { $0.id == messageID }

        if threads[threadIndex].messages.isEmpty {
            threads.remove(at: threadIndex)
            if selectedThreadID == threadID {
                deselectThread()
            }
        }
    }

    func deleteSelectedThread() {
        guard let id = selectedThreadID else { return }
        threads.removeAll { $0.id == id }
        deselectThread()
    }

    // MARK: - Toast

    func presentHiddenToast() {
        showHiddenToast = true
        toastHideTask?.cancel()
        toastHideTask = Task { @MainActor in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            showHiddenToast = false
        }
    }

    func dismissHiddenToast() {
        toastHideTask?.cancel()
        showHiddenToast = false
    }

    // MARK: - Sample data

    static let sampleThreads: [CommentThread] = [
        CommentThread(
            position: CGPoint(x: 0.62, y: 0.38),
            messages: [
                CommentMessage(
                    author: .olya,
                    text: "Add a sofa here",
                    createdAt: Calendar.current.date(bySettingHour: 14, minute: 9, second: 0, of: .now) ?? .now
                )
            ],
            isUnread: true
        ),
        CommentThread(
            position: CGPoint(x: 0.48, y: 0.52),
            messages: [
                CommentMessage(
                    author: .olya,
                    text: "Check the rug size",
                    createdAt: Calendar.current.date(bySettingHour: 13, minute: 20, second: 0, of: .now) ?? .now
                )
            ],
            isUnread: false
        ),
        CommentThread(
            position: CGPoint(x: 0.55, y: 0.58),
            messages: [
                CommentMessage(
                    author: .mira,
                    text: "Looks good from this angle",
                    createdAt: Calendar.current.date(bySettingHour: 12, minute: 5, second: 0, of: .now) ?? .now
                )
            ],
            isUnread: true
        )
    ]
}
