import SwiftUI

struct Chip: View {
    let title: String
    var isSelected: Bool = false
    var tint: Color = DS.Palette.blue
    var action: () -> Void = {}

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(DS.Typography.caption())
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .foregroundStyle(isSelected ? .white : DS.Palette.ink700)
                .background(
                    Capsule().fill(isSelected ? tint : DS.Palette.surfaceTint)
                )
        }
        .buttonStyle(.plain)
    }
}

struct LabelPill: View {
    let title: String
    let tint: Color
    let softTint: Color

    var body: some View {
        Text(title)
            .font(DS.Typography.micro())
            .padding(.horizontal, 10)
            .padding(.vertical, 5)
            .foregroundStyle(tint)
            .background(Capsule().fill(softTint))
    }
}
