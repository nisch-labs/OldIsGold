import SwiftUI
import SwiftData

struct BrowseView: View {
    @Query private var preferences: [UserPreferences]

    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var allPapers: [Paper] = []
    @State private var isLoading = true

    private var activeLevel: ExamLevel { preferences.first?.activeLevel ?? .see }

    private var paperCountsBySubject: [String: Int] {
        Dictionary(grouping: allPapers, by: \.subjectId).mapValues(\.count)
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    ScreenHeader(title: "Browse", subtitle: activeLevel.displayName)

                    NavigationLink(value: BrowseRoute.institutions(activeLevel)) {
                        InstitutionEntryRow(level: activeLevel)
                    }
                    .buttonStyle(PressableCardStyle())

                    if activeLevel == .see {
                        NavigationLink(value: BrowseRoute.provinces(activeLevel)) {
                            ProvinceEntryRow()
                        }
                        .buttonStyle(PressableCardStyle())
                    }

                    NavigationLink(value: BrowseRoute.modelQuestions(activeLevel)) {
                        ModelQuestionsEntryRow()
                    }
                    .buttonStyle(PressableCardStyle())

                    sectionLabel("Subjects")

                    if isLoading {
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(0..<6, id: \.self) { _ in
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
                            ForEach(subjects) { subject in
                                NavigationLink(value: subject) {
                                    SubjectCard(subject: subject, paperCount: paperCountsBySubject[subject.id])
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
            .background(DS.Palette.background.ignoresSafeArea())
            .scrollIndicators(.hidden)
            .toolbar(.hidden, for: .navigationBar)
            .navigationDestination(for: BrowseRoute.self) { route in
                switch route {
                case .institutions(let level):
                    InstitutionListView(level: level)
                case .institutionDetail(let institution, let level):
                    InstitutionDetailView(institution: institution, level: level)
                case .provinces(let level):
                    ProvinceListView(level: level)
                case .provinceDetail(let province, let level):
                    ProvinceDetailView(province: province, level: level)
                case .modelQuestions(let level):
                    ModelQuestionsView(level: level)
                }
            }
            .navigationDestination(for: Institution.self) { institution in
                InstitutionDetailView(institution: institution, level: activeLevel)
            }
            .navigationDestination(for: Subject.self) { subject in
                SubjectDetailView(subject: subject)
            }
            .navigationDestination(for: Paper.self) { paper in
                PDFViewerView(paper: paper)
            }
            .task(id: activeLevel) { await load() }
        }
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.sectionTitle())
            .foregroundStyle(DS.Palette.ink900)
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

enum BrowseRoute: Hashable {
    case institutions(ExamLevel)
    case institutionDetail(Institution, ExamLevel)
    case provinces(ExamLevel)
    case provinceDetail(Province, ExamLevel)
    case modelQuestions(ExamLevel)
}

private struct ModelQuestionsEntryRow: View {
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(DS.Palette.blue)
                    .frame(width: 48, height: 48)
                Image(systemName: "doc.text.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Model Questions")
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                Text("Practice with official model papers")
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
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

private struct ProvinceEntryRow: View {
    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(DS.Palette.blue)
                    .frame(width: 48, height: 48)
                Image(systemName: "map.fill")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Provinces")
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                Text("Browse SEE papers by province")
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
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

private struct InstitutionEntryRow: View {
    let level: ExamLevel

    var body: some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(DS.Palette.blue)
                    .frame(width: 48, height: 48)
                Image(systemName: iconName)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                Text(subtitle)
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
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

    private var title: String {
        switch level {
        case .see: return "Schools"
        case .grade11, .grade12: return "Colleges"
        case .bachelors, .masters: return "Colleges & Universities"
        }
    }

    private var subtitle: String {
        switch level {
        case .see: return "Browse SEE schools across Nepal"
        case .grade11, .grade12: return "Browse +2 colleges"
        case .bachelors, .masters: return "Browse colleges and universities"
        }
    }

    private var iconName: String {
        switch level {
        case .see: return "graduationcap.fill"
        case .grade11, .grade12: return "building.columns.fill"
        case .bachelors, .masters: return "building.2.fill"
        }
    }
}
