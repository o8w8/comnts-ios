import SwiftUI

/// Figma `82:7379` / `121:12316` — invite / @mention dropdown above the reply bar.
struct InviteCollaboratePicker: View {
    let people: [Collaborator]
    let onSelect: (Collaborator) -> Void
    /// Opens Figma `121:12397` invite by email sheet.
    var onOpenInviteSheet: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(action: onOpenInviteSheet) {
                HStack(spacing: 8) {
                    Image(systemName: "person.badge.plus")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                        .frame(width: 24, height: 24)

                    Text("Invite to collaborate")
                        .font(.system(size: 15, weight: .semibold))
                        .tracking(-0.2)
                        .foregroundStyle(LiquidGlassStyle.iconAlpha)
                }
                .padding(.leading, 16)
                .padding(.trailing, 24)
                .padding(.vertical, 12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Invite to collaborate")

            ForEach(people) { person in
                Button {
                    onSelect(person)
                } label: {
                    HStack(spacing: 16) {
                        if person.isEmailInvite {
                            Text(person.initial)
                                .font(.system(size: 14, weight: .bold))
                                .tracking(-0.14)
                                .foregroundStyle(Color(red: 145 / 255, green: 145 / 255, blue: 145 / 255))
                                .frame(width: 24, height: 24)
                                .background(
                                    Circle()
                                        .strokeBorder(
                                            Color(red: 148 / 255, green: 148 / 255, blue: 148 / 255),
                                            style: StrokeStyle(lineWidth: 1, dash: [3, 2])
                                        )
                                )
                        } else {
                            Text(person.initial)
                                .font(.system(size: 14, weight: .bold))
                                .tracking(-0.14)
                                .foregroundStyle(.white)
                                .frame(width: 24, height: 24)
                                .background(person.avatarColor, in: Circle())
                        }

                        VStack(alignment: .leading, spacing: 0) {
                            Text(person.isEmailInvite ? (person.email ?? person.displayName) : person.displayName)
                                .font(.system(size: 15, weight: .semibold))
                                .tracking(-0.2)
                                .foregroundStyle(LiquidGlassStyle.textAlpha)
                                .lineLimit(1)

                            if !person.isEmailInvite, let email = person.email {
                                Text(email)
                                    .font(.system(size: 15, weight: .regular))
                                    .tracking(-0.2)
                                    .foregroundStyle(LiquidGlassStyle.textTime)
                            }
                        }

                        Spacer(minLength: 0)
                    }
                    .padding(.leading, 12)
                    .padding(.trailing, 10)
                    .padding(.vertical, 8)
                    .frame(minHeight: 48)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(Color.white)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 16,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 16,
                style: .continuous
            )
        )
        .shadow(color: .black.opacity(0.18), radius: 14, y: 6)
    }
}

#Preview {
    ZStack(alignment: .bottom) {
        Color.gray.opacity(0.15).ignoresSafeArea()
        InviteCollaboratePicker(
            people: Collaborator.samples + [Collaborator.fromInvitedEmail("iheartnowhere@gmail.com")],
            onSelect: { _ in }
        )
        .padding(.bottom, 80)
    }
}
