import SwiftUI

/// Figma `121:12397` invite by email → `121:12484` success.
enum InviteCollaborateStep {
    case form
    case success
}

enum InviteAccessRole: String, CaseIterable, Identifiable {
    case viewer = "Viewer"
    case editor = "Editor"

    var id: String { rawValue }
}

struct InviteCollaborateSheet: View {
    @Binding var email: String
    @Binding var role: InviteAccessRole
    let step: InviteCollaborateStep
    let onClose: () -> Void
    let onBack: () -> Void
    let onSendInvite: () -> Void
    let onContinue: () -> Void

    @FocusState private var emailFocused: Bool

    private let sheetTopRadius: CGFloat = 36
    private let textAlpha = Color(red: 28 / 255, green: 28 / 255, blue: 28 / 255)
    private let textNeutralBeta = Color(red: 116 / 255, green: 116 / 255, blue: 116 / 255)
    private let fillGamma = Color.black.opacity(0.04)
    private let sheetBg = Color(red: 247 / 255, green: 247 / 255, blue: 247 / 255)

    private var isValidEmail: Bool {
        let trimmed = email.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.range(
            of: #"^[^\s@]+@[^\s@]+\.[^\s@]+$"#,
            options: .regularExpression
        ) != nil
    }

    var body: some View {
        VStack(spacing: 0) {
            Capsule()
                .fill(Color.black.opacity(0.24))
                .frame(width: step == .form ? 36 : 32, height: step == .form ? 5 : 4)
                .padding(.top, step == .form ? 5 : 16)
                .padding(.bottom, step == .form ? 0 : 0)

            HStack {
                if step == .success {
                    Button(action: onBack) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(LiquidGlassStyle.iconAlpha)
                            .frame(width: 24, height: 24)
                            .padding(10)
                            .background(fillGamma, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Back")
                }

                Spacer(minLength: 0)

                if step == .form {
                    Button(action: onClose) {
                        Image(systemName: "xmark")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(LiquidGlassStyle.iconAlpha)
                            .frame(width: 24, height: 24)
                            .padding(10)
                            .background(fillGamma, in: Circle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Close")
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, step == .form ? 6 : 0)
            .frame(minHeight: 44)

            switch step {
            case .form:
                formContent
            case .success:
                successContent
            }
        }
        .frame(maxWidth: .infinity)
        .background(sheetBg)
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: sheetTopRadius,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: sheetTopRadius,
                style: .continuous
            )
        )
        .onAppear {
            if step == .form {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                    emailFocused = true
                }
            }
        }
    }

    private var formContent: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                Text("Invite to collaborate")
                    .font(.system(size: 20, weight: .bold))
                    .tracking(-0.2)
                    .foregroundStyle(textAlpha)
                    .multilineTextAlignment(.center)

                Text("Invite collaborators to view, provide feedback, or edit the project in real-time")
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.2)
                    .foregroundStyle(textNeutralBeta)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 362)
            .padding(.horizontal, 40)

            VStack(spacing: 16) {
                HStack(spacing: 12) {
                    Image(systemName: "envelope")
                        .font(.system(size: 17, weight: .regular))
                        .foregroundStyle(Color(red: 145 / 255, green: 145 / 255, blue: 145 / 255))
                        .frame(width: 24, height: 24)

                    TextField("Email address", text: $email)
                        .font(.system(size: 15, weight: .regular))
                        .tracking(-0.2)
                        .foregroundStyle(textAlpha)
                        .textInputAutocapitalization(.never)
                        .keyboardType(.emailAddress)
                        .autocorrectionDisabled()
                        .focused($emailFocused)
                        .submitLabel(.done)
                        .onSubmit {
                            if isValidEmail { onSendInvite() }
                        }
                }
                .padding(16)
                .frame(minHeight: 56)
                .background(
                    RoundedRectangle(cornerRadius: 20, style: .continuous)
                        .strokeBorder(Color.black.opacity(0.44 * 0.8), lineWidth: 1)
                )

                VStack(spacing: 0) {
                    ForEach(InviteAccessRole.allCases) { option in
                        Button {
                            role = option
                        } label: {
                            HStack(spacing: 16) {
                                InviteRoleRadio(isSelected: role == option)
                                Text(option.rawValue)
                                    .font(.system(size: 15, weight: .regular))
                                    .tracking(-0.2)
                                    .foregroundStyle(Color(red: 57 / 255, green: 57 / 255, blue: 57 / 255))
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .padding(.vertical, 12)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityAddTraits(role == option ? .isSelected : [])
                    }
                }

                Button(action: onSendInvite) {
                    Text("Send Invite")
                        .font(.system(size: 17, weight: .semibold))
                        .tracking(-0.4)
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(minHeight: 56)
                        .background(LiquidGlassStyle.brandGreen, in: Capsule())
                }
                .buttonStyle(.plain)
                .disabled(!isValidEmail)
                .opacity(isValidEmail ? 1 : 0.4)
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
    }

    private var successContent: some View {
        VStack(spacing: 32) {
            ZStack {
                Image(systemName: "envelope.fill")
                    .font(.system(size: 72, weight: .regular))
                    .foregroundStyle(Color(red: 230 / 255, green: 230 / 255, blue: 230 / 255))
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 36, weight: .bold))
                    .foregroundStyle(LiquidGlassStyle.brandGreen)
                    .offset(x: 36, y: -28)
            }
            .frame(width: 156, height: 156)

            VStack(spacing: 16) {
                Text("Invitation sent")
                    .font(.system(size: 20, weight: .bold))
                    .tracking(-0.4)
                    .foregroundStyle(textAlpha)

                (
                    Text("We've emailed ")
                    + Text(email.trimmingCharacters(in: .whitespacesAndNewlines))
                        .fontWeight(.semibold)
                        .foregroundColor(textAlpha)
                    + Text(". They'll get access once they accept the invitation.")
                )
                .font(.system(size: 16, weight: .regular))
                .foregroundStyle(LiquidGlassStyle.textBeta)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: 354)

            Button(action: onContinue) {
                Text("Continue")
                    .font(.system(size: 17, weight: .semibold))
                    .tracking(-0.4)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(minHeight: 56)
                    .background(LiquidGlassStyle.brandGreen, in: Capsule())
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 24)
        .padding(.top, 16)
        .padding(.bottom, 40)
    }
}

private struct InviteRoleRadio: View {
    let isSelected: Bool

    var body: some View {
        ZStack {
            if isSelected {
                Circle()
                    .fill(LiquidGlassStyle.brandGreen)
                    .frame(width: 20, height: 20)
                Circle()
                    .fill(Color.white)
                    .frame(width: 8, height: 8)
            } else {
                Circle()
                    .strokeBorder(Color(red: 145 / 255, green: 145 / 255, blue: 145 / 255), lineWidth: 2)
                    .frame(width: 20, height: 20)
            }
        }
        .frame(width: 24, height: 24)
        .accessibilityHidden(true)
    }
}

#Preview("Form") {
    ZStack(alignment: .bottom) {
        Color.gray.opacity(0.3).ignoresSafeArea()
        InviteCollaborateSheet(
            email: .constant("test@gmail.com"),
            role: .constant(.viewer),
            step: .form,
            onClose: {},
            onBack: {},
            onSendInvite: {},
            onContinue: {}
        )
    }
}
