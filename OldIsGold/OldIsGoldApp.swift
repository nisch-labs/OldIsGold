import SwiftUI
import SwiftData

#if canImport(FirebaseCore)
import FirebaseCore
#endif

@main
struct OldIsGoldApp: App {
    init() {
        #if canImport(FirebaseCore)
        FirebaseApp.configure()
        #endif
    }

    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            FavoritePaper.self,
            DownloadedPaper.self,
            UserPreferences.self,
            RecentlyOpenedPaper.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(\.paperCatalog, makeCatalog())
        }
        .modelContainer(sharedModelContainer)
    }

    private func makeCatalog() -> PaperCatalog {
        #if canImport(FirebaseFirestore)
        return FirestorePaperCatalog()
        #else
        return MockPaperCatalog()
        #endif
    }
}
