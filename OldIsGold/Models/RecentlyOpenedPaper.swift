import Foundation
import SwiftData

@Model
final class RecentlyOpenedPaper {
    @Attribute(.unique) var paperId: String
    var subjectId: String
    var level: String
    var title: String
    var year: Int
    var pdfURLString: String
    var openedAt: Date

    init(paper: Paper, openedAt: Date = .now) {
        self.paperId = paper.id
        self.subjectId = paper.subjectId
        self.level = paper.level.rawValue
        self.title = paper.title
        self.year = paper.year
        self.pdfURLString = paper.pdfURL.absoluteString
        self.openedAt = openedAt
    }
}
