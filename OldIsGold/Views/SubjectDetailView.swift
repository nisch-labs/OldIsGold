import SwiftUI

struct SubjectDetailView: View {
    let subject: Subject

    @Environment(\.dismiss) private var dismiss

    private let gradient: GradientPair = DS.CardGradient.primary

    @Environment(\.paperCatalog) private var catalog
    @State private var papers: [Paper] = []
    @State private var isLoading = true
    @State private var selectedCategory: ExamCategory? = nil

    private var availableCategories: [ExamCategory] {
        let present = Set(papers.map(\.category))
        return ExamCategory.allCases.filter { present.contains($0) }
    }

    private var filteredPapers: [Paper] {
        guard let selectedCategory else { return papers }
        return papers.filter { $0.category == selectedCategory }
    }

    private var papersByYear: [(year: Int, papers: [Paper])] {
        let groups = Dictionary(grouping: filteredPapers, by: \.year)
        return groups
            .map { (year: $0.key, papers: $0.value) }
            .sorted { $0.year > $1.year }
    }

    var body: some View {
        VStack(spacing: 0) {
            coloredHeader
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    examTypeFilter
                        .padding(.top, 16)

                    if isLoading {
                        ProgressView().frame(maxWidth: .infinity).padding(.top, 60)
                    } else if filteredPapers.isEmpty {
                        EmptyHint(
                            icon: "doc.text.magnifyingglass",
                            title: "No papers yet",
                            subtitle: "Check back soon."
                        )
                        .padding(.top, 12)
                        .padding(.horizontal, 16)
                    } else {
                        ForEach(papersByYear, id: \.year) { group in
                            VStack(alignment: .leading, spacing: 10) {
                                Text(String(group.year))
                                    .font(DS.Typography.sectionTitle())
                                    .foregroundStyle(DS.Palette.ink900)
                                    .padding(.top, 4)
                                VStack(spacing: 10) {
                                    ForEach(group.papers) { paper in
                                        NavigationLink(value: paper) {
                                            PaperCard(paper: paper, compact: true)
                                        }
                                        .buttonStyle(PressableCardStyle())
                                    }
                                }
                            }
                            .padding(.horizontal, 16)
                        }
                    }
                }
                .padding(.bottom, 80)
            }
            .scrollIndicators(.hidden)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { await load() }
        .hideTabBar()
    }

    private var coloredHeader: some View {
        ZStack {
            VStack(spacing: 2) {
                Text(subject.name)
                    .font(DS.Typography.headline())
                    .foregroundStyle(.white)
                Text("\(subject.level.displayName) · \(subject.isOptional ? "Optional" : "Compulsory")")
                    .font(DS.Typography.caption())
                    .foregroundStyle(.white.opacity(0.85))
            }

            HStack {
                Button(action: { dismiss() }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 17, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 38, height: 38)
                        .background(Circle().fill(.white.opacity(0.18)))
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 6)
        .padding(.bottom, 16)
        .background(gradient.linear.ignoresSafeArea(edges: .top))
    }

    private var examTypeFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                Chip(title: "All",
                     isSelected: selectedCategory == nil,
                     tint: gradient.dark) {
                    selectedCategory = nil
                }
                ForEach(availableCategories) { category in
                    Chip(title: category.displayName,
                         isSelected: selectedCategory == category,
                         tint: gradient.dark) {
                        selectedCategory = category
                    }
                }
            }
            .padding(.horizontal, 16)
        }
    }

    private func load() async {
        do {
            papers = try await catalog.papers(forSubjectId: subject.id)
        } catch {
            papers = []
        }
        isLoading = false
    }
}
