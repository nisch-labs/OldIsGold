import SwiftUI

struct PaperCard: View {
    let paper: Paper
    var compact: Bool = false

    private var accent: AccentPair { DS.Accent.primary }
    // Pill text stays bright in dark mode so it reads against the deep-navy soft bg.
    private let labelTint = Color(lightHex: "#3F95EF", darkHex: "#7DB8F8")

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surface)

            VStack(alignment: .leading, spacing: 10) {
                LabelPill(title: paper.category.displayName,
                          tint: labelTint,
                          softTint: accent.soft)

                VStack(alignment: .leading, spacing: 4) {
                    Text(paper.title)
                        .font(DS.Typography.subhead())
                        .foregroundStyle(DS.Palette.ink900)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    HStack(spacing: 6) {
                        Image(systemName: "calendar")
                            .font(.system(size: 11, weight: .semibold))
                        Text(String(paper.year))
                            .monospacedDigit()
                        if let pages = paper.pageCount {
                            Text("·")
                            Text("\(pages) pages")
                        }
                    }
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
                }
            }
            .padding(16)
        }
        .frame(height: compact ? 100 : 120)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
        .softShadow()
    }
}
