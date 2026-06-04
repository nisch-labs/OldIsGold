import SwiftUI
import PDFKit
import SwiftData

struct PDFViewerView: View {
    let paper: Paper

    @Environment(\.modelContext) private var modelContext
    @Query private var favorites: [FavoritePaper]

    @State private var document: PDFDocument?
    @State private var loadError: String?
    @State private var isLoading = true

    private var isFavorited: Bool {
        favorites.contains(where: { $0.paperId == paper.id })
    }

    var body: some View {
        ZStack {
            DS.Palette.background.ignoresSafeArea()

            if let document {
                PDFKitView(document: document)
            } else if let loadError {
                errorState(message: loadError)
            } else if isLoading {
                ProgressView("Loading…")
                    .tint(DS.Palette.blue)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .principal) {
                VStack(spacing: 0) {
                    Text(paper.title)
                        .font(DS.Typography.subhead())
                        .foregroundStyle(DS.Palette.ink900)
                        .lineLimit(1)
                    Text("\(paper.category.displayName) · \(String(paper.year))")
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.ink500)
                }
            }
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: toggleFavorite) {
                    Image(systemName: isFavorited ? "bookmark.fill" : "bookmark")
                        .foregroundStyle(isFavorited ? DS.Palette.blue : DS.Palette.ink700)
                }
            }
        }
        .task { await load() }
        .hideTabBar()
    }

    private func errorState(message: String) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.largeTitle)
                .foregroundStyle(DS.Palette.warning)
            Text("Couldn't load this paper")
                .font(DS.Typography.headline())
                .foregroundStyle(DS.Palette.ink900)
            Text(message)
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Button("Retry") { Task { await load() } }
                .buttonStyle(PrimaryButtonStyle())
                .padding(.horizontal, 32)
                .padding(.top, 4)
        }
    }

    private func load() async {
        isLoading = true
        loadError = nil
        do {
            let (data, _) = try await URLSession.shared.data(from: paper.pdfURL)
            if let doc = PDFDocument(data: data) {
                document = doc
            } else {
                loadError = "The file isn't a valid PDF."
            }
        } catch {
            loadError = error.localizedDescription
        }
        isLoading = false
    }

    private func toggleFavorite() {
        if let existing = favorites.first(where: { $0.paperId == paper.id }) {
            modelContext.delete(existing)
        } else {
            modelContext.insert(FavoritePaper(paper: paper))
        }
    }
}

private struct PDFKitView: UIViewRepresentable {
    let document: PDFDocument

    func makeUIView(context: Context) -> PDFView {
        let view = PDFView()
        view.autoScales = true
        view.displayMode = .singlePageContinuous
        view.displayDirection = .vertical
        view.usePageViewController(false)
        view.backgroundColor = .secondarySystemBackground
        view.document = document
        return view
    }

    func updateUIView(_ uiView: PDFView, context: Context) {
        if uiView.document !== document {
            uiView.document = document
        }
    }
}
