import Foundation
import SwiftData

@Model
final class UserPreferences {
    var name: String?
    var selectedLevelRaw: [String]
    var favoriteSubjectIds: [String]
    var onboardingCompleted: Bool
    var createdAt: Date

    init(
        name: String? = nil,
        selectedLevels: [ExamLevel] = [],
        favoriteSubjectIds: [String] = [],
        onboardingCompleted: Bool = false
    ) {
        self.name = name
        self.selectedLevelRaw = selectedLevels.map(\.rawValue)
        self.favoriteSubjectIds = favoriteSubjectIds
        self.onboardingCompleted = onboardingCompleted
        self.createdAt = .now
    }

    var selectedLevels: [ExamLevel] {
        get { selectedLevelRaw.compactMap(ExamLevel.init(rawValue:)) }
        set { selectedLevelRaw = newValue.map(\.rawValue) }
    }

    var activeLevel: ExamLevel {
        selectedLevels.first ?? .see
    }
}
