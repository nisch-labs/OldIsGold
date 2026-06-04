import SwiftUI
import SwiftData

struct SavedView: View {
    @Query(sort: \FavoritePaper.savedAt, order: .reverse) private var bookmarks: [FavoritePaper]
    @State private var tab: Tab = .bookmarked
    @State private var bookmarkedPapers: [Paper] = []

    @Environment(\.paperCatalog) private var catalog

    enum Tab: String, CaseIterable, Identifiable {
        case bookmarked = "Bookmarked"
        case downloaded = "Downloaded"
        case recent     = "Recent"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(title: "Saved")
                    tabBar

                    VStack(spacing: 10) {
                        if bookmarks.isEmpty {
                            EmptyHint(
                                icon: "bookmark",
                                title: "Nothing saved yet",
                                subtitle: "Tap the bookmark icon on any paper to save it here."
                            )
                            .padding(.top, 8)
                        } else {
                            ForEach(bookmarkedPapers, id: \.id) { paper in
                                NavigationLink(value: paper) {
                                    PaperCard(paper: paper, compact: true)
                                }
                                .buttonStyle(PressableCardStyle())
                            }
                        }
                    }
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            .background(DS.Palette.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: Paper.self) { paper in
                PDFViewerView(paper: paper)
            }
            .task(id: bookmarks.map(\.paperId)) { await load() }
        }
    }

    private var tabBar: some View {
        HStack(spacing: 6) {
            ForEach(Tab.allCases) { t in
                Button { tab = t } label: {
                    Text(t.rawValue)
                        .font(DS.Typography.caption())
                        .foregroundStyle(tab == t ? .white : DS.Palette.ink700)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Capsule().fill(tab == t ? DS.Palette.blue : DS.Palette.surfaceTint))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    private func load() async {
        let ids = bookmarks.map(\.paperId)
        do {
            bookmarkedPapers = try await catalog.papers(ids: ids)
        } catch {
            bookmarkedPapers = []
        }
    }
}
