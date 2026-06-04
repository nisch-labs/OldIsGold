import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var preferences: [UserPreferences]

    var body: some View {
        if let prefs = preferences.first, prefs.onboardingCompleted {
            RootTabView()
        } else {
            OnboardingFlow()
        }
    }
}
