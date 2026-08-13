import SwiftUI

/// Composer that paints completed `@Handle` tokens blue (Figma 82:7451).
struct MentionComposerField: View {
    @Binding var text: String
    var placeholder: String
    var knownHandles: [String]
    var isFocused: FocusState<Bool>.Binding
    var onSubmit: () -> Void = {}

    private var attributed: AttributedString {
        guard !text.isEmpty else { return AttributedString() }
        var result = AttributedString(text)
        result.foregroundColor = LiquidGlassStyle.iconAlpha
        result.font = .system(size: 15, weight: .regular)

        let handles = Set(knownHandles.map { $0.lowercased() })
        let pattern = #"@[^\s@]+@[^\s@]+\.[^\s@]+|@[A-Za-z0-9_]+"#
        guard let regex = try? NSRegularExpression(pattern: pattern) else {
            return result
        }
        let nsRange = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in regex.matches(in: text, range: nsRange) {
            guard let range = Range(match.range, in: text) else { continue }
            let token = String(text[range])
            let isEmailMention = token.contains("@") && token.dropFirst().contains("@")
            let isKnown = handles.contains(token.lowercased())
            guard isKnown || isEmailMention else { continue }
            if let attrRange = Range(match.range, in: result) {
                result[attrRange].foregroundColor = LiquidGlassStyle.pinBlue
            }
        }
        return result
    }

    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .font(.system(size: 15, weight: .regular))
                    .tracking(-0.2)
                    .foregroundStyle(LiquidGlassStyle.textGamma)
            } else {
                Text(attributed)
                    .tracking(-0.2)
                    .lineLimit(1...4)
                    .fixedSize(horizontal: false, vertical: true)
                    .allowsHitTesting(false)
            }

            TextField("", text: $text, axis: .vertical)
                .font(.system(size: 15, weight: .regular))
                .tracking(-0.2)
                .foregroundStyle(.clear)
                .tint(LiquidGlassStyle.textAlpha)
                .lineLimit(1...4)
                .focused(isFocused)
                .textInputAutocapitalization(.sentences)
                .submitLabel(.send)
                .onSubmit(onSubmit)
        }
    }
}
