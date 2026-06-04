import SwiftUI

struct SubjectCard: View {
    let subject: Subject
    var gradient: GradientPair = DS.CardGradient.primary

    var body: some View {
        ZStack(alignment: .topLeading) {
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(gradient.linear)

            VStack(alignment: .leading, spacing: 14) {
                Image(systemName: subject.iconSystemName)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(.white)
                Spacer(minLength: 0)
                Text(subject.name)
                    .font(DS.Typography.headline())
                    .foregroundStyle(.white)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }
            .padding(16)
        }
        .frame(height: 140)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous))
    }
}
