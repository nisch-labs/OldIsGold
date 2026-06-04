import SwiftUI

struct ModelQuestionsView: View {
    let level: ExamLevel

    @Environment(\.paperCatalog) private var catalog
    @State private var papers: [Paper] = []
    @State private var subjects: [Subject] = []
    @State private var isLoading = true
    @State private var query: String = ""

    private var subjectsById: [String: Subject] {
        Dictionary(uniqueKeysWithValues: subjects.map { ($0.id, $0) })
    }

    private var filtered: [Paper] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let modelPapers = papers.filter { $0.category == .model }
        guard !trimmed.isEmpty else { return modelPapers }
        return modelPapers.filter { paper in
            paper.title.localizedCaseInsensitiveContains(trimmed)
            || (subjectsById[paper.subjectId]?.name.localizedCaseInsensitiveContains(trimmed) ?? false)
            || String(paper.year).contains(trimmed)
        }
    }

    private var grouped: [(subject: Subject, papers: [Paper])] {
        let bySubject = Dictionary(grouping: filtered, by: \.subjectId)
        return subjects.compactMap { subject in
            guard let group = bySubject[subject.id], !group.isEmpty else { return nil }
            let sorted = group.sorted { $0.year > $1.year }
            return (subject, sorted)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                searchField

                if isLoading {
                    ForEach(0..<3, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: DS.Radius.card)
                            .fill(DS.Palette.surfaceTint)
                            .frame(height: 100)
                    }
                } else if grouped.isEmpty {
                    EmptyHint(icon: query.isEmpty ? "doc.text" : "magnifyingglass",
                              title: query.isEmpty ? "No model questions yet" : "No matches",
                              subtitle: query.isEmpty
                                ? "Model questions for \(level.displayName) are coming soon."
                                : "Try a subject name or year.")
                        .padding(.top, 24)
                } else {
                    ForEach(grouped, id: \.subject.id) { group in
                        VStack(alignment: .leading, spacing: 10) {
                            Text(group.subject.name)
                                .font(DS.Typography.sectionTitle())
                                .foregroundStyle(DS.Palette.ink900)
                            VStack(spacing: 10) {
                                ForEach(group.papers) { paper in
                                    NavigationLink(value: paper) {
                                        PaperCard(paper: paper, compact: true)
                                    }
                                    .buttonStyle(PressableCardStyle())
                                }
                            }
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("Model Questions")
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .hideTabBar()
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DS.Palette.ink500)
            ZStack(alignment: .leading) {
                if query.isEmpty {
                    Text("Search model questions, subject, year…")
                        .font(DS.Typography.body())
                        .foregroundStyle(DS.Palette.ink500)
                }
                TextField("", text: $query)
                    .font(DS.Typography.body())
                    .foregroundStyle(DS.Palette.ink900)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
            }
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(DS.Palette.ink300)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Capsule().fill(DS.Palette.surfaceTint))
    }

    private func load() async {
        do {
            async let subj = catalog.subjects(for: level)
            async let pap = catalog.papers(for: level)
            subjects = try await subj
            papers = try await pap
        } catch {
            subjects = []
            papers = []
        }
        isLoading = false
    }
}
