import SwiftUI
import SwiftData

struct MenuSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]

    private var prefs: UserPreferences? { preferences.first }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }
    private var favoritesCount: Int { prefs?.favoriteSubjectIds.count ?? 0 }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 12) {
                    NavigationLink(value: MenuRoute.level) {
                        MenuRow(
                            icon: "graduationcap.fill",
                            title: "Change level",
                            subtitle: activeLevel.displayName
                        )
                    }
                    .buttonStyle(PressableCardStyle())

                    NavigationLink(value: MenuRoute.favorites) {
                        MenuRow(
                            icon: "star.fill",
                            title: "Favorite subjects",
                            subtitle: favoritesCount == 0 ? "None picked yet" : "\(favoritesCount) selected"
                        )
                    }
                    .buttonStyle(PressableCardStyle())

                    NavigationLink(value: MenuRoute.about) {
                        MenuRow(
                            icon: "info.circle.fill",
                            title: "About OldIsGold",
                            subtitle: nil
                        )
                    }
                    .buttonStyle(PressableCardStyle())
                }
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 32)
            }
            .background(DS.Palette.background.ignoresSafeArea())
            .scrollIndicators(.hidden)
            .navigationTitle("Menu")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundStyle(DS.Palette.blue)
                }
            }
            .navigationDestination(for: MenuRoute.self) { route in
                switch route {
                case .level: LevelPickerView()
                case .favorites: FavoriteSubjectsPickerView()
                case .about: AboutView()
                }
            }
        }
    }
}

private enum MenuRoute: Hashable {
    case level, favorites, about
}

private struct MenuRow: View {
    let icon: String
    let title: String
    let subtitle: String?

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(DS.Palette.blueSoft)
                    .frame(width: 44, height: 44)
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DS.Palette.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                if let subtitle {
                    Text(subtitle)
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.ink500)
                }
            }
            Spacer()
            Image(systemName: "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(DS.Palette.ink300)
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surface)
        )
        .softShadow()
    }
}

private struct LevelPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) private var dismiss
    @Query private var preferences: [UserPreferences]

    private var prefs: UserPreferences? { preferences.first }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                ForEach(ExamLevel.allCases) { level in
                    Button { select(level) } label: {
                        HStack(spacing: 14) {
                            Image(systemName: level == activeLevel ? "checkmark.circle.fill" : "circle")
                                .font(.system(size: 20, weight: .semibold))
                                .foregroundStyle(level == activeLevel ? DS.Palette.blue : DS.Palette.ink300)
                            Text(level.displayName)
                                .font(DS.Typography.headline())
                                .foregroundStyle(DS.Palette.ink900)
                            Spacer()
                        }
                        .padding(14)
                        .background(
                            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                                .fill(DS.Palette.surface)
                        )
                        .softShadow()
                    }
                    .buttonStyle(PressableCardStyle())
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("Change level")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func select(_ level: ExamLevel) {
        guard let prefs else {
            let new = UserPreferences(selectedLevels: [level], onboardingCompleted: true)
            modelContext.insert(new)
            try? modelContext.save()
            dismiss()
            return
        }
        prefs.selectedLevels = [level]
        prefs.favoriteSubjectIds = []
        try? modelContext.save()
        dismiss()
    }
}

private struct FavoriteSubjectsPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Query private var preferences: [UserPreferences]

    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var isLoading = true

    private var prefs: UserPreferences? { preferences.first }
    private var activeLevel: ExamLevel { prefs?.activeLevel ?? .see }
    private var favorites: Set<String> { Set(prefs?.favoriteSubjectIds ?? []) }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if isLoading {
                    ProgressView().padding(.top, 60)
                } else if subjects.isEmpty {
                    EmptyHint(icon: "books.vertical",
                              title: "No subjects yet",
                              subtitle: "Subjects for \(activeLevel.displayName) are coming soon.")
                        .padding(.top, 24)
                } else {
                    ForEach(subjects) { subject in
                        Button { toggle(subject) } label: {
                            HStack(spacing: 14) {
                                Image(systemName: favorites.contains(subject.id)
                                      ? "checkmark.circle.fill"
                                      : "circle")
                                    .font(.system(size: 20, weight: .semibold))
                                    .foregroundStyle(favorites.contains(subject.id) ? DS.Palette.blue : DS.Palette.ink300)
                                Image(systemName: subject.iconSystemName)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(DS.Palette.blue)
                                Text(subject.name)
                                    .font(DS.Typography.subhead())
                                    .foregroundStyle(DS.Palette.ink900)
                                Spacer()
                            }
                            .padding(14)
                            .background(
                                RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                                    .fill(DS.Palette.surface)
                            )
                            .softShadow()
                        }
                        .buttonStyle(PressableCardStyle())
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 32)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("Favorite subjects")
        .navigationBarTitleDisplayMode(.inline)
        .task(id: activeLevel) { await load() }
    }

    private func toggle(_ subject: Subject) {
        guard let prefs else { return }
        var ids = Set(prefs.favoriteSubjectIds)
        if ids.contains(subject.id) {
            ids.remove(subject.id)
        } else {
            ids.insert(subject.id)
        }
        prefs.favoriteSubjectIds = Array(ids)
        try? modelContext.save()
    }

    private func load() async {
        do {
            subjects = try await catalog.subjects(for: activeLevel)
        } catch {
            subjects = []
        }
        isLoading = false
    }
}

private struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("OldIsGold")
                        .font(DS.Typography.display(32))
                        .foregroundStyle(DS.Palette.ink900)
                    Text("Past papers for Nepalese students.")
                        .font(DS.Typography.body())
                        .foregroundStyle(DS.Palette.ink700)
                }

                infoRow(icon: "doc.text.fill", title: "Coverage",
                        body: "SEE board exams, model questions and school terminals — with +2, Bachelors and Masters coming soon.")
                infoRow(icon: "icloud.and.arrow.down.fill", title: "Offline",
                        body: "Bookmark any paper to keep reading without a connection.")
                infoRow(icon: "envelope.fill", title: "Feedback",
                        body: "Found a paper you'd like added? Reach out — we read every message.")
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func infoRow(icon: String, title: String, body: String) -> some View {
        HStack(alignment: .top, spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(DS.Palette.blueSoft)
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DS.Palette.blue)
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(DS.Typography.subhead())
                    .foregroundStyle(DS.Palette.ink900)
                Text(body)
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
            }
        }
    }
}
