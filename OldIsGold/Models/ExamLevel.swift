import Foundation

enum ExamLevel: String, Codable, CaseIterable, Identifiable, Hashable {
    case see
    case grade11
    case grade12
    case bachelors
    case masters

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .see: return "SEE"
        case .grade11: return "Grade 11"
        case .grade12: return "Grade 12"
        case .bachelors: return "Bachelors"
        case .masters: return "Masters"
        }
    }
}
