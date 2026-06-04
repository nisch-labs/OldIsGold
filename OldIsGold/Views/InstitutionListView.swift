import SwiftUI

struct InstitutionListView: View {
    let level: ExamLevel

    @Environment(\.paperCatalog) private var catalog
    @State private var institutions: [Institution] = []
    @State private var isLoading = true
    @State private var query: String = ""

    private var filteredInstitutions: [Institution] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return institutions }
        return institutions.filter {
            $0.name.localizedCaseInsensitiveContains(trimmed)
            || ($0.location?.localizedCaseInsensitiveContains(trimmed) ?? false)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                searchField
                    .padding(.bottom, 4)

                if isLoading {
                    ForEach(0..<5, id: \.self) { _ in
                        RoundedRectangle(cornerRadius: DS.Radius.card)
                            .fill(DS.Palette.surfaceTint)
                            .frame(height: 76)
                    }
                } else if filteredInstitutions.isEmpty {
                    EmptyHint(icon: query.isEmpty ? "building.2" : "magnifyingglass",
                              title: query.isEmpty ? "No institutions yet" : "No matches",
                              subtitle: query.isEmpty ? "Check back soon." : "Try a different name or city.")
                        .padding(.top, 24)
                } else {
                    ForEach(filteredInstitutions) { institution in
                        NavigationLink(value: institution) {
                            InstitutionRow(institution: institution)
                        }
                        .buttonStyle(PressableCardStyle())
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 120)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle(headerTitle)
        .navigationBarTitleDisplayMode(.inline)
        .task { await load() }
        .hideTabBar()
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DS.Palette.ink500)
            TextField(searchPlaceholder, text: $query)
                .font(DS.Typography.body())
                .foregroundStyle(DS.Palette.ink900)
                .submitLabel(.search)
                .autocorrectionDisabled()
            if !query.isEmpty {
                Button { query = "" } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundStyle(DS.Palette.ink300)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .background(Capsule().fill(DS.Palette.surfaceTint))
    }

    private var searchPlaceholder: String {
        switch level {
        case .see: return "Search schools, city…"
        case .grade11, .grade12: return "Search colleges, city…"
        case .bachelors, .masters: return "Search universities, city…"
        }
    }

    private var headerTitle: String {
        switch level {
        case .see: return "Schools"
        case .grade11, .grade12: return "Colleges"
        case .bachelors, .masters: return "Colleges & Universities"
        }
    }

    private func load() async {
        do {
            institutions = try await catalog.institutions(for: level)
        } catch {
            institutions = []
        }
        isLoading = false
    }
}

private struct InstitutionRow: View {
    let institution: Institution

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(institution.name)
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                    .lineLimit(1)
                if let location = institution.location {
                    Text(location)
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
