import SwiftUI
import SwiftData

enum MenuDestination: Hashable {
    case level
    case favorites
    case settings
    case about
}

struct SideMenu: View {
    @Environment(\.openURL) private var openURL
    @Query private var preferences: [UserPreferences]

    let onSelect: (MenuDestination) -> Void
    let onClose: () -> Void

    private var prefs: UserPreferences? { preferences.first }
    private var displayName: String { prefs?.name ?? "Friend" }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            header
                .padding(.top, 20)
                .padding(.horizontal, 20)
                .padding(.bottom, 8)

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    VStack(spacing: 4) {
                        pushRow(icon: "gearshape.fill",
                                title: "Settings",
                                subtitle: nil,
                                onTap: { onSelect(.settings) })
                    }

                    section("Help") {
                        urlRow(icon: "envelope.fill",
                               title: "Help & Feedback",
                               url: URL(string: "mailto:nisch.dev@gmail.com?subject=OldIsGold%20feedback")!)
                        urlRow(icon: "lock.shield.fill",
                               title: "Privacy Policy",
                               url: URL(string: "https://www.nixfolio.com/oldisgold/legal")!)
                        pushRow(icon: "info.circle.fill",
                                title: "About OldIsGold",
                                subtitle: nil,
                                onTap: { onSelect(.about) })
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .background(DS.Palette.surface.ignoresSafeArea())
    }

    private var header: some View {
        HStack(alignment: .center) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Menu")
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
                    .textCase(.uppercase)
                Text(displayName)
                    .font(DS.Typography.title(22))
                    .foregroundStyle(DS.Palette.ink900)
            }
            Spacer()
            Button(action: onClose) {
                Image(systemName: "xmark")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(DS.Palette.ink700)
                    .frame(width: 36, height: 36)
                    .background(Circle().fill(DS.Palette.surfaceTint))
            }
            .buttonStyle(.plain)
        }
    }

    private func section<Content: View>(_ title: String, @ViewBuilder _ content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .textCase(.uppercase)
                .padding(.horizontal, 12)
            VStack(spacing: 4) {
                content()
            }
        }
    }

    private func pushRow(icon: String, title: String, subtitle: String?, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            rowContent(icon: icon, title: title, subtitle: subtitle, trailing: .chevron)
        }
        .buttonStyle(.plain)
    }

    private func urlRow(icon: String, title: String, url: URL) -> some View {
        Button {
            onClose()
            openURL(url)
        } label: {
            rowContent(icon: icon, title: title, subtitle: nil, trailing: .external)
        }
        .buttonStyle(.plain)
    }

    private enum RowTrailing {
        case chevron
        case external
    }

    private func rowContent(icon: String, title: String, subtitle: String?, trailing: RowTrailing) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(DS.Palette.blueSoft)
                    .frame(width: 40, height: 40)
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DS.Palette.blue)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DS.Typography.subhead())
                    .foregroundStyle(DS.Palette.ink900)
                if let subtitle {
                    Text(subtitle)
                        .font(DS.Typography.caption())
                        .foregroundStyle(DS.Palette.ink500)
                }
            }
            Spacer()
            switch trailing {
            case .chevron:
                Image(systemName: "chevron.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DS.Palette.ink300)
            case .external:
                Image(systemName: "arrow.up.right")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DS.Palette.ink300)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }
}

struct LevelPickerView: View {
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

struct FavoriteSubjectsPickerView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.paperCatalog) private var catalog
    @Query private var preferences: [UserPreferences]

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

struct AboutView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 28) {
                hero
                whySection
                makerSection
                roadmapSection
                contactSection
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 48)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("About")
        .navigationBarTitleDisplayMode(.inline)
        .hideTabBar()
    }

    private var hero: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("OldIsGold")
                .font(DS.Typography.display(32))
                .foregroundStyle(DS.Palette.ink900)
            Text("Past papers for Nepalese students — free, organized, built to actually use.")
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink700)
                .fixedSize(horizontal: false, vertical: true)
                .lineSpacing(3)
        }
    }

    private var whySection: some View {
        section(title: "Why this exists") {
            paragraph(
                "Past papers in Nepal live in a thousand places. Drive folders that go private. Facebook groups buried under memes. Photocopy shops where the year you need is cut off the bottom. The apps and sites that do collect them often paywall the good ones, or stamp every page with watermarks that bleed through your highlighting."
            )
            paragraph(
                "The shortcut I wish I had as a student didn’t exist. So I built one."
            )
        }
    }

    private var makerSection: some View {
        section(title: "The maker") {
            paragraph(
                "Built by Nischal Niroula. The original idea was the Bachelor’s final-year project I worked on with Aastha, Sunam, Sanjeev, and Pratigya. That version stayed a college submission; OldIsGold is the one that actually shipped."
            )
        }
    }

    private var roadmapSection: some View {
        section(title: "What’s in here") {
            VStack(spacing: 0) {
                roadmapRow(state: .live, text: "SEE board exams, model questions, school terminals")
                Divider().background(DS.Palette.hairline).padding(.leading, 44)
                roadmapRow(state: .next, text: "+2 (Grade 11 & 12)")
                Divider().background(DS.Palette.hairline).padding(.leading, 44)
                roadmapRow(state: .planned, text: "Bachelors & Masters, by university")
            }
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                    .fill(DS.Palette.surface)
            )
            .softShadow()

            Text("Free. No ads. No watermarks. Bookmark to study later, download to study offline.")
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.top, 4)
        }
    }

    private var contactSection: some View {
        section(title: "Get in touch") {
            paragraph(
                "Found a paper you’d like added? Spotted something broken? Want to contribute? Drop me a line — I read everything."
            )
            Link(destination: URL(string: "mailto:nisch.dev@gmail.com?subject=OldIsGold")!) {
                HStack(spacing: 8) {
                    Image(systemName: "envelope.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Text("nisch.dev@gmail.com")
                        .font(DS.Typography.subhead())
                }
                .foregroundStyle(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(Capsule().fill(DS.Palette.blue))
            }
            .padding(.top, 4)
        }
    }

    private func section<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(DS.Typography.headline())
                .foregroundStyle(DS.Palette.ink900)
            content()
        }
    }

    private func paragraph(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.body())
            .foregroundStyle(DS.Palette.ink700)
            .fixedSize(horizontal: false, vertical: true)
            .lineSpacing(4)
    }

    private enum RoadmapState {
        case live, next, planned

        var icon: String {
            switch self {
            case .live: return "checkmark.circle.fill"
            case .next: return "circle.dotted"
            case .planned: return "circle"
            }
        }

        var tint: Color {
            switch self {
            case .live: return DS.Palette.success
            case .next: return DS.Palette.blue
            case .planned: return DS.Palette.ink300
            }
        }

        var label: String {
            switch self {
            case .live: return "Live"
            case .next: return "Next"
            case .planned: return "Planned"
            }
        }
    }

    private func roadmapRow(state: RoadmapState, text: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: state.icon)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(state.tint)
                .frame(width: 24)
            Text(text)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink900)
            Spacer()
            Text(state.label)
                .font(DS.Typography.caption())
                .foregroundStyle(state.tint)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
    }
}
