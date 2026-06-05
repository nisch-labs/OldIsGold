import SwiftUI
import SwiftData

struct RootView: View {
    @Query private var preferences: [UserPreferences]
    @AppStorage("appearancePreference") private var appearanceRaw: String = AppearancePreference.system.rawValue

    private var appearance: AppearancePreference {
        AppearancePreference(rawValue: appearanceRaw) ?? .system
    }

    var body: some View {
        Group {
            if let prefs = preferences.first, prefs.onboardingCompleted {
                RootTabView()
            } else {
                OnboardingFlow()
            }
        }
        .preferredColorScheme(appearance.colorScheme)
    }
}
