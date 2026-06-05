import SwiftUI
import SwiftData

struct SettingsView: View {
    @Query private var downloads: [DownloadedPaper]
    @AppStorage("appearancePreference") private var appearanceRaw: String = AppearancePreference.system.rawValue

    private var appearance: AppearancePreference {
        AppearancePreference(rawValue: appearanceRaw) ?? .system
    }

    private var storageDisplay: String {
        let bytes = downloads.reduce(0) { $0 + $1.fileSizeBytes }
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useAll]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                sectionLabel("Appearance")
                cardGroup {
                    appearanceRow
                }

                sectionLabel("Storage")
                cardGroup {
                    staticRow(icon: "internaldrive.fill",
                              title: "Used by downloads",
                              trailing: storageDisplay)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, 40)
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .scrollIndicators(.hidden)
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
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
            row(icon: "paintbrush.fill",
                title: "Theme",
                trailing: appearance.displayName)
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

    private func row(icon: String, title: String, trailing: String) -> some View {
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
}
