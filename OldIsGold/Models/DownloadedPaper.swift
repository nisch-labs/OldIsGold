import Foundation
import SwiftData

@Model
final class DownloadedPaper {
    @Attribute(.unique) var paperId: String
    var subjectId: String
    var level: String
    var title: String
    var year: Int
    var localFileName: String
    var fileSizeBytes: Int
    var downloadedAt: Date

    init(
        paper: Paper,
        localFileName: String,
        fileSizeBytes: Int,
        downloadedAt: Date = .now
    ) {
        self.paperId = paper.id
        self.subjectId = paper.subjectId
        self.level = paper.level.rawValue
        self.title = paper.title
        self.year = paper.year
        self.localFileName = localFileName
        self.fileSizeBytes = fileSizeBytes
        self.downloadedAt = downloadedAt
    }
}
