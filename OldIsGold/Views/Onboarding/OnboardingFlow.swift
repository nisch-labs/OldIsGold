import SwiftUI
import SwiftData

struct OnboardingFlow: View {
    @Environment(\.modelContext) private var modelContext

    @State private var step: Int = 0
    @State private var name: String = ""
    @State private var selectedLevel: ExamLevel? = nil
    @State private var selectedSubjectIds: Set<String> = []

    var body: some View {
        ZStack {
            switch step {
            case 0:
                OnboardingWelcomeView(name: $name, onContinue: { step = 1 })
                    .transition(.opacity)
            case 1:
                OnboardingLevelView(
                    selectedLevel: $selectedLevel,
                    onBack: { step = 0 },
                    onContinue: {
                        if selectedLevel == .see {
                            step = 2
                        } else {
                            complete()
                        }
                    }
                )
                .transition(.opacity)
            case 2:
                if let level = selectedLevel {
                    OnboardingSubjectsView(
                        selectedLevel: level,
                        selectedSubjectIds: $selectedSubjectIds,
                        onBack: { step = 1 },
                        onDone: complete,
                        onSkip: complete
                    )
                    .transition(.opacity)
                }
            default:
                EmptyView()
            }
        }
        .animation(.easeInOut(duration: 0.25), value: step)
    }

    private func complete() {
        let prefs = UserPreferences(
            name: name.trimmingCharacters(in: .whitespaces).isEmpty ? nil : name,
            selectedLevels: selectedLevel.map { [$0] } ?? [],
            favoriteSubjectIds: Array(selectedSubjectIds),
            onboardingCompleted: true
        )
        modelContext.insert(prefs)
        try? modelContext.save()
    }
}
