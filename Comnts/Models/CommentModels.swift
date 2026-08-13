import Foundation
import SwiftUI

enum EditorMode: Equatable {
    case editing
    case commenting
}

struct CommentAuthor: Identifiable, Equatable {
    let id: UUID
    let username: String
    let initial: String
    let avatarColor: Color

    static let olya = CommentAuthor(
        id: UUID(uuidString: "A0000000-0000-0000-0000-000000000001")!,
        username: "olya.wo",
        initial: "o",
        avatarColor: LiquidGlassStyle.avatarBlue
    )

    static let mira = CommentAuthor(
        id: UUID(uuidString: "A0000000-0000-0000-0000-000000000002")!,
        username: "mira.s",
        initial: "M",
        avatarColor: Color(red: 0.95, green: 0.75, blue: 0.20)
    )

    static let current = olya
}

/// People you can invite / @mention (Figma 82:7379).
struct Collaborator: Identifiable, Equatable {
    let id: UUID
    let displayName: String
    let email: String?
    let initial: String
    let avatarColor: Color
    /// Figma 121:12359 — invited email row in @ picker (dashed avatar).
    var isEmailInvite: Bool = false

    /// Inserted into the draft as `@Maria_Ra` or `@email@gmail.com`
    var mentionHandle: String {
        if isEmailInvite, let email {
            return "@" + email
        }
        return "@" + displayName.replacingOccurrences(of: " ", with: "_")
    }

    /// Email shown as the only line in the picker (Figma 121:12316).
    static func fromInvitedEmail(_ email: String) -> Collaborator {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        let initial = String(trimmed.prefix(1)).uppercased()
        return Collaborator(
            id: UUID(),
            displayName: trimmed,
            email: trimmed,
            initial: initial.isEmpty ? "?" : initial,
            avatarColor: .clear,
            isEmailInvite: true
        )
    }

    static let samples: [Collaborator] = [
        Collaborator(
            id: UUID(uuidString: "B0000000-0000-0000-0000-000000000001")!,
            displayName: "Maria Ra",
            email: "myravchik@gmail.com",
            initial: "M",
            avatarColor: Color(red: 1 / 255, green: 106 / 255, blue: 225 / 255) // #016AE1
        ),
        Collaborator(
            id: UUID(uuidString: "B0000000-0000-0000-0000-000000000002")!,
            displayName: "Daria Sorokina",
            email: nil,
            initial: "D",
            avatarColor: Color(red: 113 / 255, green: 181 / 255, blue: 19 / 255) // #71B513
        ),
        Collaborator(
            id: UUID(uuidString: "B0000000-0000-0000-0000-000000000003")!,
            displayName: "Kieran Shepherd",
            email: "nixa_lazuxo54@hotmail.com",
            initial: "F",
            avatarColor: Color(red: 157 / 255, green: 88 / 255, blue: 207 / 255) // #9D58CF
        ),
    ]
}

struct CommentMessage: Identifiable, Equatable {
    let id: UUID
    let author: CommentAuthor
    var text: String
    let createdAt: Date

    init(
        id: UUID = UUID(),
        author: CommentAuthor,
        text: String,
        createdAt: Date = .now
    ) {
        self.id = id
        self.author = author
        self.text = text
        self.createdAt = createdAt
    }
}

struct CommentThread: Identifiable, Equatable {
    let id: UUID
    /// Normalized position on the canvas (0...1)
    var position: CGPoint
    var messages: [CommentMessage]
    /// `true` = unread (solid blue); `false` = read (white bubble)
    var isUnread: Bool

    init(
        id: UUID = UUID(),
        position: CGPoint,
        messages: [CommentMessage],
        isUnread: Bool = true
    ) {
        self.id = id
        self.position = position
        self.messages = messages
        self.isUnread = isUnread
    }

    var replyCount: Int { messages.count }

    var pinLabel: String {
        if messages.isEmpty {
            return CommentAuthor.current.initial.uppercased()
        }
        if messages.count == 1 {
            return messages[0].author.initial.uppercased()
        }
        return "\(messages.count)"
    }

    var pinUsesCountStyle: Bool {
        messages.count > 1 && isUnread
    }

    /// Avatar fill for the pin — same as the author color in the reply list.
    var pinAvatarColor: Color {
        if messages.count > 1 {
            return LiquidGlassStyle.pinCountDark
        }
        return (messages.first?.author ?? CommentAuthor.current).avatarColor
    }

    /// Kept for any callers; prefer CommentPinView(isUnread:).
    var pinFillColor: Color {
        if pinUsesCountStyle {
            return LiquidGlassStyle.pinCountDark
        }
        if isUnread {
            return LiquidGlassStyle.pinBlue
        }
        return .white
    }

    var pinForegroundColor: Color { .white }

    var pinShowsBorder: Bool { false }
}

enum EditorTab: String, CaseIterable, Identifiable {
    case rooms = "Rooms"
    case construction = "Construction"
    case interior = "Interior"
    case exterior = "Exterior"
    case search = "Search"

    var id: String { rawValue }

    var systemImage: String {
        switch self {
        case .rooms: return "square.split.bottomrightquarter"
        case .construction: return "hammer"
        case .interior: return "sofa.fill"
        case .exterior: return "tree"
        case .search: return "magnifyingglass"
        }
    }
}
