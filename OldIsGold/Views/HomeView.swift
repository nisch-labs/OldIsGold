import SwiftUI
import SwiftData

struct HomeView: View {
    @Binding var navPath: NavigationPath
    let onOpenMenu: () -> Void

    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var allPapers: [Paper] = []
    @State private var isLoading = true
    @State private var searchText: String = ""

    private var bookmarkedPapers: [Paper] {
        let ids = Set(bookmarks.map(\.paperId))
        return allPapers.filter { ids.contains($0.id) }
    }

    private var continueReadingPaper: Paper? {
        guard let recent = recents.first else { return nil }
        return allPapers.first { $0.id == recent.paperId }
    }

    private var paperCountsBySubject: [String: Int] {
        Dictionary(grouping: allPapers, by: \.subjectId).mapValues(\.count)
    }

    @Query(sort: \FavoritePaper.savedAt, order: .reverse) private var bookmarks: [FavoritePaper]
    @Query(sort: \RecentlyOpenedPaper.openedAt, order: .reverse) private var recents: [RecentlyOpenedPaper]
    @Query private var preferences: [UserPreferences]

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    private var prefs: UserPreferences? { preferences.first }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }
    private var greetingName: String { prefs?.name ?? "there" }

    var body: some View {
        NavigationStack(path: $navPath) {
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    HeroHeader(
                        greeting: greetingHeader,
                        name: greetingName,
                        searchText: $searchText,
                        onMenu: onOpenMenu
                    )

                    if trimmedQuery.isEmpty {
                        subjectSection
                        continueReadingSection
                        bookmarksSection
                    } else {
                        searchResultsSection
                    }

                    Color.clear.frame(height: 24)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 100)
            }
            .background(DS.Palette.background.ignoresSafeArea())
            .scrollIndicators(.hidden)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Subject.self) { subject in
                SubjectDetailView(subject: subject)
            }
            .navigationDestination(for: Paper.self) { paper in
                PDFViewerView(paper: paper)
            }
            .navigationDestination(for: MenuDestination.self) { dest in
                switch dest {
                case .level:     LevelPickerView()
                case .favorites: FavoriteSubjectsPickerView()
                case .settings:  SettingsView()
                case .about:     AboutView()
                }
            }
            .task(id: activeLevel) { await load() }
        }
    }

    private var greetingHeader: String {
        let hour = Calendar.current.component(.hour, from: .now)
        switch hour {
        case 5..<12:  return "Good morning,"
        case 12..<17: return "Good afternoon,"
        case 17..<22: return "Good evening,"
        default:      return "Hello,"
        }
    }

    private var subjectSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Subjects",
                          subtitle: activeLevel.displayName,
                          trailing: subjects.count > 4 ? "See all" : nil)

            if isLoading {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(0..<4, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: DS.Radius.card)
                            .fill(DS.Palette.surfaceTint)
                            .frame(height: 140)
                    }
                }
            } else if subjects.isEmpty {
                EmptyHint(icon: "books.vertical",
                          title: "No subjects yet",
                          subtitle: "Subjects for \(activeLevel.displayName) are coming soon.")
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(displayedSubjects()) { subject in
                        NavigationLink(value: subject) {
                            SubjectCard(subject: subject, paperCount: paperCountsBySubject[subject.id])
                        }
                        .buttonStyle(PressableCardStyle())
                    }
                }
            }
        }
    }

    private var continueReadingSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Continue Reading", subtitle: nil, trailing: nil)

            if let paper = continueReadingPaper {
                NavigationLink(value: paper) {
                    PaperCard(paper: paper)
                }
                .buttonStyle(PressableCardStyle())
            } else {
                EmptyHint(icon: "book", title: "No recent papers", subtitle: "Open any paper to see it here.")
            }
        }
    }

    private var bookmarksSection: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeader(title: "Bookmarked",
                          subtitle: nil,
                          trailing: bookmarks.isEmpty ? nil : "See all")

            if bookmarks.isEmpty {
                EmptyHint(icon: "bookmark", title: "Nothing bookmarked", subtitle: "Tap the bookmark icon on any paper to save it.")
            } else {
                VStack(spacing: 10) {
                    ForEach(bookmarkedPapers.prefix(3), id: \.id) { paper in
                        NavigationLink(value: paper) {
                            PaperCard(paper: paper, compact: true)
                        }
                        .buttonStyle(PressableCardStyle())
                    }
                }
            }
        }
    }

    private func sectionHeader(title: String, subtitle: String?, trailing: String?) -> some View {
        HStack(alignment: .firstTextBaseline) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DS.Typography.sectionTitle())
                    .foregroundStyle(DS.Palette.ink900)
                if let subtitle {
                    Text(subtitle)
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.ink500)
                }
            }
            Spacer()
            if let trailing {
                Button(action: {}) {
                    Text(trailing)
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.blue)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func displayedSubjects() -> [Subject] {
        let favorites = Set(prefs?.favoriteSubjectIds ?? [])
        if favorites.isEmpty {
            return Array(subjects.prefix(4))
        }
        let preferred = subjects.filter { favorites.contains($0.id) }
        let remaining = subjects.filter { !favorites.contains($0.id) }
        return Array((preferred + remaining).prefix(4))
    }

    private var trimmedQuery: String {
        searchText.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var matchingSubjects: [Subject] {
        guard !trimmedQuery.isEmpty else { return [] }
        return subjects.filter {
            $0.name.localizedCaseInsensitiveContains(trimmedQuery)
        }
    }

    private var matchingPapers: [Paper] {
        guard !trimmedQuery.isEmpty else { return [] }
        return allPapers.filter {
            $0.title.localizedCaseInsensitiveContains(trimmedQuery)
            || $0.category.displayName.localizedCaseInsensitiveContains(trimmedQuery)
            || String($0.year).contains(trimmedQuery)
        }
    }

    private var searchResultsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            if matchingSubjects.isEmpty && matchingPapers.isEmpty {
                EmptyHint(
                    icon: "magnifyingglass",
                    title: "No matches",
                    subtitle: "Try a subject name, paper title, year or category."
                )
            } else {
                if !matchingSubjects.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        sectionHeader(title: "Subjects",
                                      subtitle: "\(matchingSubjects.count) match\(matchingSubjects.count == 1 ? "" : "es")",
                                      trailing: nil)
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(matchingSubjects) { subject in
                                NavigationLink(value: subject) {
                                    SubjectCard(subject: subject)
                                }
                                .buttonStyle(PressableCardStyle())
                            }
                        }
                    }
                }
                if !matchingPapers.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        sectionHeader(title: "Papers",
                                      subtitle: "\(matchingPapers.count) match\(matchingPapers.count == 1 ? "" : "es")",
                                      trailing: nil)
                        VStack(spacing: 10) {
                            ForEach(matchingPapers.prefix(20)) { paper in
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
    }

    private func load() async {
        do {
            async let subj = catalog.subjects(for: activeLevel)
            async let pap  = catalog.papers(for: activeLevel)
            subjects  = try await subj
            allPapers = try await pap
        } catch {
            subjects = []
            allPapers = []
        }
        isLoading = false
    }
}

struct EmptyHint: View {
    let icon: String
    let title: String
    let subtitle: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 22))
                .foregroundStyle(DS.Palette.ink500)
            Text(title)
                .font(DS.Typography.subhead())
                .foregroundStyle(DS.Palette.ink900)
            Text(subtitle)
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
        .padding(.horizontal, 24)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surfaceTint)
        )
    }
}
