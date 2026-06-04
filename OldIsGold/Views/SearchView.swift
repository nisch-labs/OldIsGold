import SwiftUI

struct SearchView: View {
    @State private var query: String = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ScreenHeader(title: "Search")
                    searchField

                    Group {
                        sectionTitle("Recent searches")
                        VStack(spacing: 10) {
                            ForEach(["Math 2079", "Computer Sem 5", "SEE English model"], id: \.self) { item in
                                HStack(spacing: 12) {
                                    Image(systemName: "clock.arrow.circlepath")
                                        .foregroundStyle(DS.Palette.ink500)
                                    Text(item)
                                        .font(DS.Typography.body())
                                        .foregroundStyle(DS.Palette.ink900)
                                    Spacer()
                                }
                                .padding(14)
                                .background(
                                    RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                                        .fill(DS.Palette.surface)
                                )
                                .softShadow()
                            }
                        }
                    }

                    Group {
                        sectionTitle("Popular")
                        FlowLayout(spacing: 8) {
                            ForEach(["SEE Math", "BBA Economics", "+2 Science Physics", "BSc CSIT Sem 3"], id: \.self) { tag in
                                Chip(title: tag, isSelected: false, tint: DS.Palette.blue)
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            .background(DS.Palette.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(DS.Palette.ink500)
            TextField("Find papers, subjects, years…", text: $query)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink900)
                .submitLabel(.search)
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(DS.Palette.ink300)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Capsule().fill(DS.Palette.surfaceTint))
    }

    private func sectionTitle(_ s: String) -> some View {
        Text(s)
            .font(DS.Typography.sectionTitle())
            .foregroundStyle(DS.Palette.ink900)
    }
}

struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.width ?? .infinity
        var x: CGFloat = 0, y: CGFloat = 0, lineHeight: CGFloat = 0, maxX: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > width {
                x = 0; y += lineHeight + spacing; lineHeight = 0
            }
            x += size.width + spacing
            maxX = max(maxX, x - spacing)
            lineHeight = max(lineHeight, size.height)
        }
        return CGSize(width: maxX, height: y + lineHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x: CGFloat = bounds.minX, y: CGFloat = bounds.minY, lineHeight: CGFloat = 0
        for sv in subviews {
            let size = sv.sizeThatFits(.unspecified)
            if x + size.width > bounds.maxX {
                x = bounds.minX; y += lineHeight + spacing; lineHeight = 0
            }
            sv.place(at: CGPoint(x: x, y: y), proposal: .unspecified)
            x += size.width + spacing
            lineHeight = max(lineHeight, size.height)
        }
    }
}
