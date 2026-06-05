import SwiftUI
import SwiftData

struct ProfileView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]
    @Query private var downloads: [DownloadedPaper]
    @Query private var bookmarks: [FavoritePaper]

    @AppStorage("appearancePreference") private var appearanceRaw: String = AppearancePreference.system.rawValue

    private var prefs: UserPreferences? { preferences.first }
    private var displayName: String { prefs?.name ?? "Friend" }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }
    private var favoritesCount: Int { prefs?.favoriteSubjectIds.count ?? 0 }

    private var appearance: AppearancePreference {
        get { AppearancePreference(rawValue: appearanceRaw) ?? .system }
    }

    private var storageDisplay: String {
        let totalBytes = downloads.reduce(0) { $0 + $1.fileSizeBytes }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(totalBytes))
    }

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

                    sectionLabel("Settings")
                    cardGroup {
                        appearanceRow
                        Divider().background(DS.Palette.hairline).padding(.leading, 52)
                        staticRow(icon: "internaldrive.fill",
                                  title: "Storage used",
                                  trailing: storageDisplay)
                    }

                    sectionLabel("About")
                    cardGroup {
                        Link(destination: URL(string: "mailto:hello@oldisgold.app?subject=OldIsGold%20feedback")!) {
                            row(icon: "envelope.fill",
                                title: "Help & Feedback",
                                trailing: nil)
                        }
                        Divider().background(DS.Palette.hairline).padding(.leading, 52)
                        Link(destination: URL(string: "https://oldisgold.app/privacy")!) {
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

    private var appearanceRow: some View {
        Menu {
            ForEach(AppearancePreference.allCases) { pref in
                Button {
                    appearanceRaw = pref.rawValue
                } label: {
                    if appearance == pref {
                        Label(pref.displayName, systemImage: "checkmark")
                    } else {
                        Text(pref.displayName)
                    }
                }
            }
        } label: {
            row(icon: "paintbrush.fill", title: "Appearance", trailing: appearance.displayName)
        }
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

    private func staticRow(icon: String, title: String, trailing: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(DS.Palette.blue)
                .frame(width: 24)
            Text(title)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink900)
            Spacer()
            Text(trailing)
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }

    private var appVersion: String {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "1.0"
        let build = Bundle.main.object(forInfoDictionaryKey: "CFBundleVersion") as? String ?? "1"
        return "Version \(version) (\(build))"
    }
}
