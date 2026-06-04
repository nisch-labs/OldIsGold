import SwiftUI

struct ProvinceListView: View {
    let level: ExamLevel

    @State private var query: String = ""

    private var filtered: [Province] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return Province.allCases }
        return Province.allCases.filter {
            $0.displayName.localizedCaseInsensitiveContains(trimmed)
            || $0.subtitle.localizedCaseInsensitiveContains(trimmed)
        }
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                searchField
                    .padding(.bottom, 4)

                if filtered.isEmpty {
                    EmptyHint(icon: "magnifyingglass",
                              title: "No matches",
                              subtitle: "Try a province or city name.")
                        .padding(.top, 24)
                } else {
                    ForEach(filtered) { province in
                        NavigationLink(value: BrowseRoute.provinceDetail(province, level)) {
                            ProvinceRow(province: province)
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
        .navigationTitle("Provinces")
        .navigationBarTitleDisplayMode(.inline)
        .hideTabBar()
    }

    private var searchField: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(DS.Palette.ink500)
            ZStack(alignment: .leading) {
                if query.isEmpty {
                    Text("Search provinces, city…")
                        .font(DS.Typography.body())
                        .foregroundStyle(DS.Palette.ink500)
                }
                TextField("", text: $query)
                    .font(DS.Typography.body())
                    .foregroundStyle(DS.Palette.ink900)
                    .submitLabel(.search)
                    .autocorrectionDisabled()
            }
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
}

private struct ProvinceRow: View {
    let province: Province

    var body: some View {
        HStack(spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text(province.displayName)
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                Text(province.subtitle)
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
