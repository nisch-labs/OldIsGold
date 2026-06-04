import Foundation

#if canImport(FirebaseFirestore)
import FirebaseFirestore

struct FirestorePaperCatalog: PaperCatalog {
    private var db: Firestore { Firestore.firestore() }

    func subjects(for level: ExamLevel) async throws -> [Subject] {
        let snap = try await db.collection("subjects")
            .whereField("level", isEqualTo: level.rawValue)
            .getDocuments()
        return snap.documents.compactMap(decodeSubject)
    }

    func papers(forSubjectId subjectId: String) async throws -> [Paper] {
        let snap = try await db.collection("papers")
            .whereField("subjectId", isEqualTo: subjectId)
            .getDocuments()
        return snap.documents.compactMap(decodePaper)
    }

    func papers(for level: ExamLevel) async throws -> [Paper] {
        let snap = try await db.collection("papers")
            .whereField("level", isEqualTo: level.rawValue)
            .getDocuments()
        return snap.documents.compactMap(decodePaper)
    }

    func paper(id: String) async throws -> Paper? {
        let snap = try await db.collection("papers").document(id).getDocument()
        guard snap.exists else { return nil }
        return decodePaper(snap)
    }

    func papers(ids: [String]) async throws -> [Paper] {
        guard !ids.isEmpty else { return [] }
        // Firestore `in` takes up to 30 values per query; chunk if needed.
        let chunks = stride(from: 0, to: ids.count, by: 30).map {
            Array(ids[$0 ..< min($0 + 30, ids.count)])
        }
        var out: [Paper] = []
        for chunk in chunks {
            let snap = try await db.collection("papers")
                .whereField(FieldPath.documentID(), in: chunk)
                .getDocuments()
            out.append(contentsOf: snap.documents.compactMap(decodePaper))
        }
        return out
    }

    func institutions(for level: ExamLevel) async throws -> [Institution] {
        let snap = try await db.collection("institutions")
            .whereField("levels", arrayContains: level.rawValue)
            .getDocuments()
        return snap.documents.compactMap(decodeInstitution)
    }

    // MARK: - Decoding

    private func decodeSubject(_ doc: QueryDocumentSnapshot) -> Subject? {
        let data = doc.data()
        guard
            let name = data["name"] as? String,
            let levelRaw = data["level"] as? String,
            let level = ExamLevel(rawValue: levelRaw)
        else { return nil }
        return Subject(
            id: doc.documentID,
            name: name,
            level: level,
            iconSystemName: data["iconSystemName"] as? String ?? "book.closed",
            accentColorHex: data["accentColorHex"] as? String ?? "#3B82F6",
            isOptional: data["isOptional"] as? Bool ?? false
        )
    }

    private func decodePaper(_ doc: DocumentSnapshot) -> Paper? {
        guard let data = doc.data() else { return nil }
        guard
            let subjectId = data["subjectId"] as? String,
            let levelRaw = data["level"] as? String,
            let level = ExamLevel(rawValue: levelRaw),
            let categoryRaw = data["category"] as? String,
            let category = ExamCategory(rawValue: categoryRaw),
            let year = data["year"] as? Int,
            let title = data["title"] as? String,
            let urlString = data["pdfURL"] as? String,
            let pdfURL = URL(string: urlString)
        else { return nil }

        let province = (data["province"] as? String).flatMap(Province.init(rawValue:))

        return Paper(
            id: doc.documentID,
            subjectId: subjectId,
            level: level,
            category: category,
            year: year,
            title: title,
            term: data["term"] as? Int,
            schoolId: data["schoolId"] as? String,
            province: province,
            pdfURL: pdfURL,
            pageCount: data["pageCount"] as? Int
        )
    }

    private func decodeInstitution(_ doc: QueryDocumentSnapshot) -> Institution? {
        let data = doc.data()
        guard
            let name = data["name"] as? String,
            let kindRaw = data["kind"] as? String,
            let kind = InstitutionKind(rawValue: kindRaw),
            let levelsRaw = data["levels"] as? [String]
        else { return nil }
        let levels = levelsRaw.compactMap(ExamLevel.init(rawValue:))
        return Institution(
            id: doc.documentID,
            name: name,
            kind: kind,
            location: data["location"] as? String,
            levels: levels
        )
    }
}
#endif
