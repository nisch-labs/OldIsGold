import SwiftUI

struct HeroHeader: View {
    let greeting: String
    let name: String
    @Binding var searchText: String
    var onMenu: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(greeting)
                        .font(DS.Typography.title(24))
                        .foregroundStyle(.white.opacity(0.95))
                    Text(name)
                        .font(DS.Typography.title(26))
                        .foregroundStyle(.white)
                }
                Spacer()
                Button(action: onMenu) {
                    Image(systemName: "line.3.horizontal")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(.white)
                        .frame(width: 40, height: 40)
                        .background(Circle().fill(Color.white.opacity(0.18)))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 10) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(DS.Palette.ink500)
                ZStack(alignment: .leading) {
                    if searchText.isEmpty {
                        Text("Find papers, subjects, years…")
                            .font(DS.Typography.body())
                            .foregroundStyle(DS.Palette.ink500)
                    }
                    TextField("", text: $searchText)
                        .font(DS.Typography.body())
                        .foregroundStyle(DS.Palette.ink900)
                        .textInputAutocapitalization(.never)
                        .submitLabel(.search)
                }
                if !searchText.isEmpty {
                    Button {
                        searchText = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 16))
                            .foregroundStyle(DS.Palette.ink300)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .background(Capsule().fill(DS.Palette.surface))
        }
        .padding(20)
        .background {
            RoundedRectangle(cornerRadius: DS.Radius.hero, style: .continuous)
                .fill(DS.Palette.blue)
                .overlay(alignment: .topLeading) {
                    ZStack {
                        Circle()
                            .fill(Color.white.opacity(0.12))
                            .frame(width: 220, height: 220)
                            .offset(x: 180, y: -120)

                        Circle()
                            .fill(Color.white.opacity(0.08))
                            .frame(width: 140, height: 140)
                            .offset(x: 240, y: 30)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .allowsHitTesting(false)
                }
                .clipShape(RoundedRectangle(cornerRadius: DS.Radius.hero, style: .continuous))
        }
    }
}
