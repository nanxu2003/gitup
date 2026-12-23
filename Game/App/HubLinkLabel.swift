import SwiftUI

struct HubLinkLabel: View {
    let title: String
    let detail: String
    let icon: String
    var highlighted = false

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(icon)
                    .resizable().scaledToFit()
                    .frame(width: 23, height: 23)
                    .accessibilityHidden(true)
                Text(title)
                    .font(.system(.subheadline, design: .serif, weight: .black))
                    .foregroundStyle(Ink.inkDark)
                Spacer(minLength: 2)
                Image(systemName: "chevron.right")
                    .font(.caption2.bold())
                    .foregroundStyle(Ink.vermilion)
                    .accessibilityHidden(true)
            }
            Text(detail)
                .font(.caption.weight(.medium))
                .foregroundStyle(Ink.inkSub)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.horizontal, 18)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
        .gameCard(highlighted ? .cardActive : .cardParchment)
        .accessibilityElement(children: .combine)
    }
}
