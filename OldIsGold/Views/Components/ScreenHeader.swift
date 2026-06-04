import SwiftUI

struct ScreenHeader: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
                .font(DS.Typography.title(28))
                .foregroundStyle(DS.Palette.ink900)
            if let subtitle {
                Text(subtitle)
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
