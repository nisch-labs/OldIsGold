import Foundation

enum InstitutionKind: String, Codable, CaseIterable, Hashable {
    case school
    case college
    case university

    var displayName: String {
        switch self {
        case .school: return "School"
        case .college: return "College"
        case .university: return "University"
        }
    }
}

struct Institution: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let kind: InstitutionKind
    let location: String?
    let levels: [ExamLevel]

    init(id: String, name: String, kind: InstitutionKind, location: String? = nil, levels: [ExamLevel]) {
        self.id = id
        self.name = name
        self.kind = kind
        self.location = location
        self.levels = levels
    }
}
