import SwiftUI
import SwiftData

struct SavedView: View {
    @Query(sort: \FavoritePaper.savedAt, order: .reverse) private var bookmarks: [FavoritePaper]
    @Query(sort: \DownloadedPaper.downloadedAt, order: .reverse) private var downloads: [DownloadedPaper]
    @Query(sort: \RecentlyOpenedPaper.openedAt, order: .reverse) private var recents: [RecentlyOpenedPaper]

    @State private var tab: Tab = .bookmarked
    @State private var bookmarkedPapers: [Paper] = []
    @State private var downloadedPapers: [Paper] = []
    @State private var recentPapers: [Paper] = []

    @Environment(\.paperCatalog) private var catalog

    enum Tab: String, CaseIterable, Identifiable {
        case bookmarked = "Bookmarked"
        case downloaded = "Downloaded"
        case recent     = "Recent"
        var id: String { rawValue }
    }

    private var papersForCurrentTab: [Paper] {
        switch tab {
        case .bookmarked: return bookmarkedPapers
        case .downloaded: return downloadedPapers
        case .recent:     return Array(recentPapers.prefix(5))
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(title: "Saved")
                    tabBar

                    VStack(spacing: 10) {
                        if papersForCurrentTab.isEmpty {
                            emptyState
                                .padding(.top, 8)
                        } else {
                            ForEach(papersForCurrentTab, id: \.id) { paper in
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
            .task(id: bookmarks.map(\.paperId)) { await loadBookmarks() }
            .task(id: downloads.map(\.paperId)) { await loadDownloads() }
            .task(id: recents.map(\.paperId)) { await loadRecents() }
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

    private var emptyState: EmptyHint {
        switch tab {
        case .bookmarked:
            return EmptyHint(
                icon: "bookmark",
                title: "Nothing bookmarked",
                subtitle: "Tap the bookmark icon on any paper to save it here."
            )
        case .downloaded:
            return EmptyHint(
                icon: "arrow.down.circle",
                title: "Nothing downloaded",
                subtitle: "Tap the download icon on any paper to keep it offline."
            )
        case .recent:
            return EmptyHint(
                icon: "clock.arrow.circlepath",
                title: "No recent papers",
                subtitle: "Open any paper to see it here."
            )
        }
    }

    private func loadBookmarks() async {
        bookmarkedPapers = (try? await catalog.papers(ids: bookmarks.map(\.paperId))) ?? []
    }

    private func loadDownloads() async {
        downloadedPapers = (try? await catalog.papers(ids: downloads.map(\.paperId))) ?? []
    }

    private func loadRecents() async {
        recentPapers = (try? await catalog.papers(ids: recents.map(\.paperId))) ?? []
    }
}
