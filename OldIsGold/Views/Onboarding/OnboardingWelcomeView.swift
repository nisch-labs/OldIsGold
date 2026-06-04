import SwiftUI

struct OnboardingWelcomeView: View {
    @Binding var name: String
    let onContinue: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Spacer().frame(height: 12)

            ZStack {
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .fill(DS.Palette.blueSoft)
                    .frame(width: 84, height: 84)
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 38, weight: .semibold))
                    .foregroundStyle(DS.Palette.blue)
            }

            VStack(alignment: .leading, spacing: 8) {
                Text("Welcome to")
                    .font(DS.Typography.title(22))
                    .foregroundStyle(DS.Palette.ink700)
                Text("OldIsGold.")
                    .font(DS.Typography.display(40))
                    .foregroundStyle(DS.Palette.ink900)
            }

            Text("Every past paper for Nepalese students — SEE, +2, Bachelors, Masters. Bookmark, download, study offline.")
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink700)
                .lineSpacing(3)

            VStack(alignment: .leading, spacing: 8) {
                Text("What should we call you?")
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
                    .textCase(.uppercase)
                TextField("Your name", text: $name)
                    .font(DS.Typography.body())
                    .foregroundStyle(DS.Palette.ink900)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                            .fill(DS.Palette.surfaceTint)
                    )
                    .submitLabel(.next)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.words)
            }

            Spacer()

            Button("Get started", action: onContinue)
                .buttonStyle(PrimaryButtonStyle())

            HStack { Spacer(); StepDots(total: 3, active: 0); Spacer() }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .padding(.top, 24)
        .background(DS.Palette.background.ignoresSafeArea())
    }
}
