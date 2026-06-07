import SwiftUI
import SwiftData

struct ProfileView: View {
    @Query private var preferences: [UserPreferences]
    @Query private var downloads: [DownloadedPaper]
    @Query private var bookmarks: [FavoritePaper]

    private var prefs: UserPreferences? { preferences.first }
    private var displayName: String { prefs?.name ?? "Friend" }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }
    private var favoritesCount: Int { prefs?.favoriteSubjectIds.count ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ScreenHeader(title: "Profile")
                    profileCard

                    sectionLabel("My level")
                    cardGroup {
                        NavigationLink {
                            LevelPickerView()
                        } label: {
                            row(icon: "graduationcap.fill",
                                title: activeLevel.displayName,
                                trailing: "Change")
                        }
                    }

                    sectionLabel("Favorites")
                    cardGroup {
                        NavigationLink {
                            FavoriteSubjectsPickerView()
                        } label: {
                            row(icon: "star.fill",
                                title: "Favorite subjects",
                                trailing: favoritesCount == 0 ? "None" : "\(favoritesCount)")
                        }
                    }

                    cardGroup {
                        NavigationLink {
                            SettingsView()
                        } label: {
                            row(icon: "gearshape.fill",
                                title: "Settings",
                                trailing: nil)
                        }
                    }

                    sectionLabel("About")
                    cardGroup {
                        Link(destination: URL(string: "mailto:nisch.dev@gmail.com?subject=OldIsGold%20feedback")!) {
                            row(icon: "envelope.fill",
                                title: "Help & Feedback",
                                trailing: nil)
                        }
                        Divider().background(DS.Palette.hairline).padding(.leading, 52)
                        Link(destination: URL(string: "https://www.nixfolio.com/oldisgold/legal")!) {
                            row(icon: "lock.shield.fill",
                                title: "Privacy Policy",
                                trailing: nil)
                        }
                    }

                    Text(appVersion)
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.ink500)
                        .frame(maxWidth: .infinity, alignment: .center)
                        .padding(.top, 8)
                }
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 120)
            }
            .scrollIndicators(.hidden)
            .background(DS.Palette.background.ignoresSafeArea())
            .toolbar(.hidden, for: .navigationBar)
        }
    }

    private var profileCard: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(displayName)
                .font(DS.Typography.headline())
                .foregroundStyle(DS.Palette.ink900)
            Text("\(activeLevel.displayName) · \(bookmarks.count) bookmarked · \(downloads.count) offline")
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surface)
        )
        .softShadow()
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.caption())
            .foregroundStyle(DS.Palette.ink500)
            .textCase(.uppercase)
            .padding(.leading, 4)
    }

    private func cardGroup<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            content()
        }
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surface)
        )
        .softShadow()
    }

    private func row(icon: String, title: String, trailing: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(DS.Palette.blue)
                .frame(width: 24)
            Text(title)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink900)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
            }
            Image(systemName: "chevron.right")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(DS.Palette.ink300)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .contentShape(Rectangle())
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "Version \(version) (\(build))"
    }
}
