import Foundation

struct Paper: Codable, Identifiable, Hashable {
    let id: String
    let subjectId: String
    let level: ExamLevel
    let category: ExamCategory
    let year: Int
    let title: String
    let term: Int?
    let schoolId: String?
    let province: Province?
    let pdfURL: URL
    let pageCount: Int?

    init(
        id: String,
        subjectId: String,
        level: ExamLevel,
        category: ExamCategory,
        year: Int,
        title: String,
        term: Int? = nil,
        schoolId: String? = nil,
        province: Province? = nil,
        pdfURL: URL,
        pageCount: Int? = nil
    ) {
        self.id = id
        self.subjectId = subjectId
        self.level = level
        self.category = category
        self.year = year
        self.title = title
        self.term = term
        self.schoolId = schoolId
        self.province = province
        self.pdfURL = pdfURL
        self.pageCount = pageCount
    }
}
