import SwiftUI

struct ProfileView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    ScreenHeader(title: "Profile")
                    profileCard
                    sectionGroup("My levels", rows: [
                        Row(icon: "graduationcap", title: "SEE", trailing: nil),
                        Row(icon: "books.vertical", title: "TU · BSc CSIT", trailing: nil),
                        Row(icon: "pencil", title: "Edit my levels", trailing: nil, tint: DS.Palette.blue),
                    ])
                    sectionGroup("Settings", rows: [
                        Row(icon: "paintbrush", title: "Appearance", trailing: "System"),
                        Row(icon: "internaldrive", title: "Storage", trailing: "24 MB"),
                        Row(icon: "bell", title: "Notifications", trailing: nil),
                    ])
                    sectionGroup("About", rows: [
                        Row(icon: "square.and.arrow.up", title: "Submit a paper", trailing: nil),
                        Row(icon: "questionmark.circle", title: "Help & feedback", trailing: nil),
                        Row(icon: "doc.text", title: "Privacy policy", trailing: nil),
                    ])
                    Text("Version 1.0.0")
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
        HStack(spacing: 14) {
            ZStack {
                Circle()
                    .fill(DS.Palette.blue)
                    .frame(width: 56, height: 56)
                Text("N")
                    .font(DS.Typography.title(22))
                    .foregroundStyle(.white)
            }
            VStack(alignment: .leading, spacing: 2) {
                Text("Nischal")
                    .font(DS.Typography.headline())
                    .foregroundStyle(DS.Palette.ink900)
                Text("Not signed in")
                    .font(DS.Typography.caption())
                    .foregroundStyle(DS.Palette.ink500)
            }
            Spacer()
            Button("Sign in") {}
                .font(DS.Typography.caption())
                .foregroundStyle(.white)
                .padding(.horizontal, 14).padding(.vertical, 8)
                .background(Capsule().fill(DS.Palette.blue))
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                .fill(DS.Palette.surface)
        )
        .softShadow()
    }

    private struct Row: Identifiable {
        let id = UUID()
        let icon: String
        let title: String
        let trailing: String?
        var tint: Color = DS.Palette.ink700
    }

    private func sectionGroup(_ title: String, rows: [Row]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(DS.Typography.caption())
                .foregroundStyle(DS.Palette.ink500)
                .textCase(.uppercase)
                .padding(.leading, 4)
            VStack(spacing: 0) {
                ForEach(rows) { row in
                    HStack(spacing: 12) {
                        Image(systemName: row.icon)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(row.tint)
                            .frame(width: 24)
                        Text(row.title)
                            .font(DS.Typography.body())
                            .foregroundStyle(row.tint)
                        Spacer()
                        if let trailing = row.trailing {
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
                    if row.id != rows.last?.id {
                        Divider().background(DS.Palette.hairline).padding(.leading, 52)
                    }
                }
            }
            .background(
                RoundedRectangle(cornerRadius: DS.Radius.card, style: .continuous)
                    .fill(DS.Palette.surface)
            )
            .softShadow()
        }
    }
}
