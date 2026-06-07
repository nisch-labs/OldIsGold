import SwiftUI

struct LevelBrowseView: View {
    let level: ExamLevel
    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var allPapers: [Paper] = []
    @State private var isLoading = true

    private var paperCountsBySubject: [String: Int] {
        Dictionary(grouping: allPapers, by: \.subjectId).mapValues(\.count)
    }

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                if level == .see {
                    if isLoading {
                        skeletons
                    } else if subjects.isEmpty {
                        comingSoon
                    } else {
                        sectionLabel("Subjects")
                        LazyVGrid(columns: columns, spacing: 14) {
                            ForEach(subjects) { subject in
                                NavigationLink(value: subject) {
                                    SubjectCard(subject: subject, paperCount: paperCountsBySubject[subject.id])
                                }
                                .buttonStyle(PressableCardStyle())
                            }
                        }
                    }
                } else {
                    comingSoon
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle(level.displayName)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .hideTabBar()
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.sectionTitle())
            .foregroundStyle(DS.Palette.ink900)
    }

    private var skeletons: some View {
        LazyVGrid(columns: columns, spacing: 14) {
            ForEach(0..<6, id: \.self) { _ in
                RoundedRectangle(cornerRadius: DS.Radius.card)
                    .fill(DS.Palette.surfaceTint)
                    .frame(height: 140)
            }
        }
    }

    private var comingSoon: some View {
        VStack(spacing: 14) {
            Image(systemName: "hourglass")
                .font(.system(size: 36, weight: .light))
                .foregroundStyle(DS.Palette.ink500)
            Text("Coming soon")
                .font(DS.Typography.title(22))
                .foregroundStyle(DS.Palette.ink900)
            Text(comingSoonSubtitle)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink500)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 32)
    }

    private var comingSoonSubtitle: String {
        switch level {
        case .see: return "No SEE subjects available yet."
        case .grade11, .grade12: return "Stream → Subject browsing arrives in the next update."
        case .bachelors, .masters: return "University → Program → Semester browsing arrives in the next update."
        }
    }

    private func load() async {
        do {
            async let subj = catalog.subjects(for: level)
            async let pap  = catalog.papers(for: level)
            subjects  = try await subj
            allPapers = try await pap
        } catch {
            subjects = []
            allPapers = []
        }
        isLoading = false
    }
}
