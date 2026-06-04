import SwiftUI

struct OnboardingLevelView: View {
    @Binding var selectedLevel: ExamLevel?
    let onBack: () -> Void
    let onContinue: () -> Void

    private let sections: [(title: String, levels: [ExamLevel])] = [
        ("School",      [.see]),
        ("High School", [.grade11, .grade12]),
        ("Higher Education", [.bachelors, .masters]),
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 22) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("What do you study?")
                            .font(DS.Typography.display(28))
                            .foregroundStyle(DS.Palette.ink900)
                        Text("Pick the one that fits you. You can change this later.")
                            .font(DS.Typography.body())
                            .foregroundStyle(DS.Palette.ink500)
                    }

                    ForEach(sections, id: \.title) { section in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(section.title)
                                .font(DS.Typography.caption())
                                .foregroundStyle(DS.Palette.ink500)
                                .textCase(.uppercase)
                            FlowLayout(spacing: 10) {
                                ForEach(section.levels) { level in
                                    LevelChip(
                                        level: level,
                                        isSelected: selectedLevel == level,
                                        select: { selectedLevel = level }
                                    )
                                }
                            }
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 14) {
                Button(action: onContinue) {
                    Text(selectedLevel.map { "Continue  ·  \($0.displayName)" } ?? "Continue")
                }
                .buttonStyle(PrimaryButtonStyle())
                .disabled(selectedLevel == nil)
                .opacity(selectedLevel == nil ? 0.55 : 1)

                HStack { Spacer(); StepDots(total: 3, active: 1); Spacer() }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .padding(.top, 12)
        .background(DS.Palette.background.ignoresSafeArea())
    }

    private var header: some View {
        HStack {
            Button(action: onBack) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DS.Palette.ink700)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(DS.Palette.surfaceTint))
            }
            .buttonStyle(.plain)
            Spacer()
            Text("Step 2 of 3")
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
        }
    }
}

private struct LevelChip: View {
    let level: ExamLevel
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16, weight: .semibold))
                Text(level.displayName)
                    .font(DS.Typography.subhead())
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .foregroundStyle(isSelected ? Color.white : DS.Palette.ink900)
            .background(Capsule().fill(isSelected ? DS.Palette.blue : DS.Palette.surfaceTint))
        }
        .buttonStyle(.plain)
    }
}
