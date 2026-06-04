import Foundation

struct Subject: Codable, Identifiable, Hashable {
    let id: String
    let name: String
    let level: ExamLevel
    let iconSystemName: String
    let accentColorHex: String
    let isOptional: Bool

    init(
        id: String,
        name: String,
        level: ExamLevel,
        iconSystemName: String = "book.closed",
        accentColorHex: String = "#3B82F6",
        isOptional: Bool = false
    ) {
        self.id = id
        self.name = name
        self.level = level
        self.iconSystemName = iconSystemName
        self.accentColorHex = accentColorHex
        self.isOptional = isOptional
    }
}
