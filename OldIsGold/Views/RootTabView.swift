import SwiftUI

struct RootTabView: View {
    @State private var selection: Tab = .home
    @State private var isTabBarHidden: Bool = false
    @State private var isMenuOpen: Bool = false
    @State private var homeNavPath = NavigationPath()

    private let drawerWidth: CGFloat = 280

    enum Tab: Hashable {
        case home, browse, search, saved, profile
    }

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .trailing) {
                tabSurface
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .offset(x: isMenuOpen ? -drawerWidth : 0)
                    .allowsHitTesting(!isMenuOpen)

                Color.black
                    .opacity(isMenuOpen ? 0.25 : 0)
                    .ignoresSafeArea()
                    .allowsHitTesting(isMenuOpen)
                    .onTapGesture { isMenuOpen = false }

                SideMenu(
                    onSelect: handleSelection(_:),
                    onClose: { isMenuOpen = false }
                )
                .frame(width: drawerWidth)
                .offset(x: isMenuOpen ? 0 : drawerWidth)
            }
            .animation(.easeInOut(duration: 0.28), value: isMenuOpen)
        }
        .background(DS.Palette.background.ignoresSafeArea())
    }

    private var tabSurface: some View {
        ZStack(alignment: .bottom) {
            Group {
                switch selection {
                case .home:
                    HomeView(
                        navPath: $homeNavPath,
                        onOpenMenu: { isMenuOpen = true }
                    )
                case .browse:  BrowseView()
                case .search:  SearchView()
                case .saved:   SavedView()
                case .profile: ProfileView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)

            if !isTabBarHidden {
                FloatingTabBar(selection: $selection)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 8)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
            }
        }
        .background(DS.Palette.background.ignoresSafeArea())
        .onPreferenceChange(HideTabBarPreferenceKey.self) { hidden in
            withAnimation(.easeInOut(duration: 0.2)) {
                isTabBarHidden = hidden
            }
        }
    }

    private func handleSelection(_ destination: MenuDestination) {
        isMenuOpen = false
        selection = .home
        homeNavPath.append(destination)
    }
}

struct HideTabBarPreferenceKey: PreferenceKey {
    static var defaultValue: Bool = false
    static func reduce(value: inout Bool, nextValue: () -> Bool) {
        value = value || nextValue()
    }
}

extension View {
    func hideTabBar(_ hidden: Bool = true) -> some View {
        preference(key: HideTabBarPreferenceKey.self, value: hidden)
    }
}

private struct FloatingTabBar: View {
    @Binding var selection: RootTabView.Tab

    private let items: [(tab: RootTabView.Tab, icon: String, label: String)] = [
        (.home, "house.fill", "Home"),
        (.browse, "square.grid.2x2.fill", "Browse"),
        (.search, "magnifyingglass", "Search"),
        (.saved, "bookmark.fill", "Saved"),
        (.profile, "person.fill", "Profile"),
    ]

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items, id: \.tab) { item in
                TabBarButton(
                    item: item,
                    isSelected: selection == item.tab,
                    select: { selection = item.tab }
                )
                .animation(.spring(response: 0.35, dampingFraction: 0.85), value: selection)
            }
        }
        .padding(6)
        .background(
            Capsule().fill(DS.Palette.surface)
        )
        .softShadow()
    }
}

private struct TabBarButton: View {
    let item: (tab: RootTabView.Tab, icon: String, label: String)
    let isSelected: Bool
    let select: () -> Void

    var body: some View {
        Button(action: select) {
            HStack(spacing: 6) {
                Image(systemName: item.icon)
                    .font(.system(size: 15, weight: .semibold))
                if isSelected {
                    Text(item.label)
                        .font(DS.Typography.caption())
                        .lineLimit(1)
                }
            }
            .foregroundStyle(isSelected ? DS.Palette.buttonText : DS.Palette.ink500)
            .padding(.horizontal, isSelected ? 14 : 10)
            .padding(.vertical, 10)
            .frame(maxWidth: isSelected ? .infinity : nil)
            .background(
                Capsule().fill(isSelected ? DS.Palette.buttonFill : Color.clear)
            )
        }
        .buttonStyle(.plain)
    }
}
