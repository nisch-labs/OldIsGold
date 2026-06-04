import SwiftUI

struct OnboardingSubjectsView: View {
    let selectedLevel: ExamLevel
    @Binding var selectedSubjectIds: Set<String>
    let onBack: () -> Void
    let onDone: () -> Void
    let onSkip: () -> Void

    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var isLoading = true

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            header

            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Pick your subjects.")
                            .font(DS.Typography.display(28))
                            .foregroundStyle(DS.Palette.ink900)
                        Text("We'll show new papers for these first on Home.")
                            .font(DS.Typography.body())
                            .foregroundStyle(DS.Palette.ink500)
                    }

                    if isLoading {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 40)
                    } else if subjects.isEmpty {
                        emptyState
                    } else {
                        FlowLayout(spacing: 10) {
                            ForEach(subjects) { subject in
                                SubjectChip(
                                    subject: subject,
                                    isSelected: selectedSubjectIds.contains(subject.id),
                                    toggle: { toggle(subject) }
                                )
                            }
                        }
                    }
                }
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)

            VStack(spacing: 14) {
                Button(selectedSubjectIds.isEmpty ? "Done"
                                                 : "Done  ·  \(selectedSubjectIds.count) picked",
                       action: onDone)
                    .buttonStyle(PrimaryButtonStyle())
                HStack { Spacer(); StepDots(total: 3, active: 2); Spacer() }
            }
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 24)
        .padding(.top, 12)
        .background(DS.Palette.background.ignoresSafeArea())
        .task { await load() }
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
            Text("Step 3 of 3")
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
            Spacer()
            Button("Skip", action: onSkip)
                .font(DS.Typography.subhead())
                .foregroundStyle(DS.Palette.blue)
        }
    }

    private var emptyState: some View {
        VStack(spacing: 8) {
            Image(systemName: "books.vertical")
                .font(.system(size: 28, weight: .light))
                .foregroundStyle(DS.Palette.ink500)
            Text("No subjects yet for your picks")
                .font(DS.Typography.subhead())
                .foregroundStyle(DS.Palette.ink900)
            Text("You can skip this step. We'll add more soon.")
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
    }

    private func toggle(_ subject: Subject) {
        if selectedSubjectIds.contains(subject.id) {
            selectedSubjectIds.remove(subject.id)
        } else {
            selectedSubjectIds.insert(subject.id)
        }
    }

    private func load() async {
        subjects = (try? await catalog.subjects(for: selectedLevel)) ?? []
        isLoading = false
    }
}

private struct SubjectChip: View {
    let subject: Subject
    let isSelected: Bool
    let toggle: () -> Void

    var body: some View {
        Button(action: toggle) {
            HStack(spacing: 8) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : subject.iconSystemName)
                    .font(.system(size: 15, weight: .semibold))
                Text(subject.name)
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
