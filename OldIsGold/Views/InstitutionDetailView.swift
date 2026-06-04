import SwiftUI

struct InstitutionDetailView: View {
    let institution: Institution
    let level: ExamLevel

    @Environment(\.paperCatalog) private var catalog
    @State private var subjects: [Subject] = []
    @State private var isLoading = true

    private let columns = [
        GridItem(.flexible(), spacing: 14),
        GridItem(.flexible(), spacing: 14),
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                sectionLabel("Subjects · \(level.displayName)")

                if isLoading {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: DS.Radius.card)
                                .fill(DS.Palette.surfaceTint)
                                .frame(height: 140)
                        }
                    }
                } else if subjects.isEmpty {
                    EmptyHint(icon: "books.vertical",
                              title: "No subjects yet",
                              subtitle: "Subjects for this level are coming soon.")
                } else {
                    LazyVGrid(columns: columns, spacing: 14) {
                        ForEach(subjects) { subject in
                            NavigationLink(value: subject) {
                                SubjectCard(subject: subject)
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
        .navigationTitle(institution.name)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .hideTabBar()
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(DS.Typography.sectionTitle())
            .foregroundStyle(DS.Palette.ink900)
    }

    private func load() async {
        do {
            subjects = try await catalog.subjects(for: level)
        } catch {
            subjects = []
        }
        isLoading = false
    }
}
