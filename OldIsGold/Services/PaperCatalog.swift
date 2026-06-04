import Foundation
import SwiftUI

protocol PaperCatalog {
    func subjects(for level: ExamLevel) async throws -> [Subject]
    func papers(forSubjectId subjectId: String) async throws -> [Paper]
    func papers(for level: ExamLevel) async throws -> [Paper]
    func paper(id: String) async throws -> Paper?
    func papers(ids: [String]) async throws -> [Paper]
    func institutions(for level: ExamLevel) async throws -> [Institution]
}

struct MockPaperCatalog: PaperCatalog {
    func subjects(for level: ExamLevel) async throws -> [Subject] {
        switch level {
        case .see:
            return SampleData.seeSubjects
        default:
            return []
        }
    }

    func papers(forSubjectId subjectId: String) async throws -> [Paper] {
        SampleData.seePapers.filter { $0.subjectId == subjectId }
    }

    func papers(for level: ExamLevel) async throws -> [Paper] {
        switch level {
        case .see: return SampleData.seePapers
        default: return []
        }
    }

    func paper(id: String) async throws -> Paper? {
        SampleData.seePapers.first { $0.id == id }
    }

    func papers(ids: [String]) async throws -> [Paper] {
        let set = Set(ids)
        return SampleData.seePapers.filter { set.contains($0.id) }
    }

    func institutions(for level: ExamLevel) async throws -> [Institution] {
        SampleData.institutions.filter { $0.levels.contains(level) }
    }
}

private struct PaperCatalogKey: EnvironmentKey {
    static let defaultValue: PaperCatalog = MockPaperCatalog()
}

extension EnvironmentValues {
    var paperCatalog: PaperCatalog {
        get { self[PaperCatalogKey.self] }
        set { self[PaperCatalogKey.self] = newValue }
    }
}

enum SampleData {
    static let seeSubjects: [Subject] = [
        Subject(id: "see-nepali", name: "Nepali",
                level: .see, iconSystemName: "character.book.closed",
                accentColorHex: "#DC2626"),
        Subject(id: "see-english", name: "English",
                level: .see, iconSystemName: "textformat.abc",
                accentColorHex: "#2563EB"),
        Subject(id: "see-math", name: "Mathematics",
                level: .see, iconSystemName: "x.squareroot",
                accentColorHex: "#7C3AED"),
        Subject(id: "see-science", name: "Science & Technology",
                level: .see, iconSystemName: "atom",
                accentColorHex: "#059669"),
        Subject(id: "see-social", name: "Social Studies",
                level: .see, iconSystemName: "globe.asia.australia",
                accentColorHex: "#EA580C"),
        Subject(id: "see-hpe", name: "Health, Pop. & Env.",
                level: .see, iconSystemName: "heart.text.square",
                accentColorHex: "#DB2777"),
        Subject(id: "see-opt-comp", name: "Computer Science",
                level: .see, iconSystemName: "desktopcomputer",
                accentColorHex: "#0891B2", isOptional: true),
        Subject(id: "see-opt-account", name: "Accountancy",
                level: .see, iconSystemName: "chart.bar.doc.horizontal",
                accentColorHex: "#CA8A04", isOptional: true),
    ]

    static let institutions: [Institution] = [
        Institution(id: "inst-budhanilkantha", name: "Budhanilkantha School",
                    kind: .school, location: "Kathmandu",
                    levels: [.see, .grade11, .grade12]),
        Institution(id: "inst-stxaviers-school", name: "St. Xavier's School",
                    kind: .school, location: "Jawalakhel",
                    levels: [.see]),
        Institution(id: "inst-galaxy", name: "Galaxy Public School",
                    kind: .school, location: "Kathmandu",
                    levels: [.see]),
        Institution(id: "inst-gems", name: "GEMS School",
                    kind: .school, location: "Lalitpur",
                    levels: [.see]),
        Institution(id: "inst-trinity", name: "Trinity International College",
                    kind: .college, location: "Dillibazar",
                    levels: [.grade11, .grade12, .bachelors]),
        Institution(id: "inst-stxaviers-college", name: "St. Xavier's College",
                    kind: .college, location: "Maitighar",
                    levels: [.grade11, .grade12, .bachelors]),
        Institution(id: "inst-nist", name: "NIST College",
                    kind: .college, location: "Lainchaur",
                    levels: [.grade11, .grade12]),
        Institution(id: "inst-prasadi", name: "Prasadi Academy",
                    kind: .college, location: "Sano Thimi",
                    levels: [.grade11, .grade12]),
        Institution(id: "inst-tu", name: "Tribhuvan University",
                    kind: .university, location: "Kirtipur",
                    levels: [.bachelors, .masters]),
        Institution(id: "inst-ku", name: "Kathmandu University",
                    kind: .university, location: "Dhulikhel",
                    levels: [.bachelors, .masters]),
        Institution(id: "inst-pu", name: "Pokhara University",
                    kind: .university, location: "Pokhara",
                    levels: [.bachelors, .masters]),
        Institution(id: "inst-purbu", name: "Purbanchal University",
                    kind: .university, location: "Biratnagar",
                    levels: [.bachelors, .masters]),
    ]

    static let seePapers: [Paper] = {
        let years = [2080, 2079, 2078, 2077, 2076]
        let placeholder = URL(string: "https://www.africau.edu/images/default/sample.pdf")!
        var all: [Paper] = []
        for subject in seeSubjects {
            for year in years {
                all.append(
                    Paper(
                        id: "\(subject.id)-board-\(year)",
                        subjectId: subject.id,
                        level: .see,
                        category: .board,
                        year: year,
                        title: "\(subject.name) — Board Exam \(year)",
                        pdfURL: placeholder
                    )
                )
            }
            all.append(
                Paper(
                    id: "\(subject.id)-model-2080",
                    subjectId: subject.id,
                    level: .see,
                    category: .model,
                    year: 2080,
                    title: "\(subject.name) — Model Question 2080",
                    pdfURL: placeholder
                )
            )
            for term in 1...3 {
                all.append(
                    Paper(
                        id: "\(subject.id)-terminal-\(term)-2080",
                        subjectId: subject.id,
                        level: .see,
                        category: .terminal,
                        year: 2080,
                        title: "\(subject.name) — \(ordinal(term)) Terminal 2080",
                        term: term,
                        pdfURL: placeholder
                    )
                )
            }
        }
        return all
    }()

    private static func ordinal(_ n: Int) -> String {
        switch n {
        case 1: return "First"
        case 2: return "Second"
        case 3: return "Third"
        case 4: return "Fourth"
        default: return "\(n)"
        }
    }
}
