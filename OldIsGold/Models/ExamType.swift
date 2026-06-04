import Foundation

enum ExamCategory: String, Codable, CaseIterable, Identifiable, Hashable {
    case board
    case preBoard
    case model
    case terminal
    case midTerm
    case monthly
    case unitTest
    case other

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .board: return "Board"
        case .preBoard: return "Pre-Board"
        case .model: return "Model"
        case .terminal: return "Terminal"
        case .midTerm: return "Mid-Term"
        case .monthly: return "Monthly"
        case .unitTest: return "Unit Test"
        case .other: return "Other"
        }
    }
}
