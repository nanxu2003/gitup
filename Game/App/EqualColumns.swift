import SwiftUI

struct EqualColumns: Layout {
    let gap: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard !subviews.isEmpty else { return .zero }
        let gaps = CGFloat(subviews.count - 1) * gap
        let width = proposal.width ?? (subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0) * CGFloat(subviews.count) + gaps
        let column = max(0, (width - gaps) / CGFloat(subviews.count))
        let height = subviews.map {
            $0.sizeThatFits(.init(width: column, height: nil)).height
        }.max() ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard !subviews.isEmpty else { return }
        let column = max(0, (bounds.width - CGFloat(subviews.count - 1) * gap) / CGFloat(subviews.count))
        for (index, view) in subviews.enumerated() {
            view.place(at: CGPoint(x: bounds.minX + CGFloat(index) * (column + gap), y: bounds.minY),
                       anchor: .topLeading, proposal: .init(width: column, height: bounds.height))
        }
    }
}

struct AdaptiveColumns<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let gap: CGFloat
    @ViewBuilder let content: () -> Content

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: gap))
            : AnyLayout(EqualColumns(gap: gap))
        layout { content() }
    }
}
