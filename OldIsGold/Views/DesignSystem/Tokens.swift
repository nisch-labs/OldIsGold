import SwiftUI

enum DS {
    enum Palette {
        static let background   = Color(lightHex: "#FEFEFE", darkHex: "#0F1115")
        static let surface      = Color(lightHex: "#FFFFFF", darkHex: "#1A1D24")
        static let surfaceTint  = Color(lightHex: "#F4F6FB", darkHex: "#22262F")
        static let surfaceMuted = Color(lightHex: "#EEF1F8", darkHex: "#2A2E37")

        // Most brand colors stay constant across modes; the primary blue darkens to navy in dark mode.
        static let blueDeep        = Color(hex: "#2C6C9A")
        static let blueDeepSoft    = Color(lightHex: "#DCE7F0", darkHex: "#1A3D5C")
        static let blueBright      = Color(lightHex: "#3F95EF", darkHex: "#2C4A7C")
        static let blueBrightSoft  = Color(lightHex: "#DCEAFB", darkHex: "#1E3A56")
        static let mustard         = Color(hex: "#EEC25E")
        static let mustardSoft     = Color(lightHex: "#FAEFD2", darkHex: "#3A2E1A")
        static let crimson         = Color(hex: "#C72E5C")
        static let crimsonSoft     = Color(lightHex: "#F5DCE5", darkHex: "#3D1A28")
        static let wine            = Color(hex: "#7C2D4F")
        static let wineSoft        = Color(lightHex: "#EAD7DF", darkHex: "#2E1622")

        static let blue        = blueBright
        static let blueSoft    = blueBrightSoft
        static let coral       = crimson
        static let coralSoft   = crimsonSoft

        static let ink900   = Color(lightHex: "#111827", darkHex: "#F2F4F8")
        static let ink700   = Color(lightHex: "#374151", darkHex: "#D5D9E0")
        static let ink500   = Color(lightHex: "#6B7280", darkHex: "#9CA3B0")
        static let ink300   = Color(lightHex: "#D1D5DB", darkHex: "#4A505B")
        static let hairline = Color(lightHex: "#E5E7EB", darkHex: "#2F333D")

        static let success = Color(hex: "#16A34A")
        static let warning = Color(hex: "#F59E0B")
        static let error   = crimson
    }

    enum Spacing {
        static let xs: CGFloat = 4
        static let s: CGFloat  = 8
        static let m: CGFloat  = 12
        static let l: CGFloat  = 16
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 48
    }

    enum Radius {
        static let chip: CGFloat = 12
        static let card: CGFloat = 20
        static let hero: CGFloat = 28
        static let pill: CGFloat = 999
    }

    enum Typography {
        static func display(_ size: CGFloat = 30) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
        static func title(_ size: CGFloat = 22) -> Font {
            .system(size: size, weight: .bold, design: .rounded)
        }
        static func sectionTitle() -> Font {
            .system(size: 20, weight: .bold, design: .rounded)
        }
        static func headline() -> Font {
            .system(size: 17, weight: .semibold, design: .rounded)
        }
        static func subhead() -> Font {
            .system(size: 15, weight: .semibold, design: .rounded)
        }
        static func body() -> Font {
            .system(size: 15, weight: .regular)
        }
        static func caption() -> Font {
            .system(size: 13, weight: .medium)
        }
        static func micro() -> Font {
            .system(size: 11, weight: .semibold, design: .rounded)
        }
    }
}

extension DS {
    enum Accent {
        static let primary = AccentPair(solid: DS.Palette.blue, soft: DS.Palette.blueSoft)
        static let secondary = AccentPair(solid: DS.Palette.coral, soft: DS.Palette.coralSoft)
    }

    enum CardGradient {
        static let primary    = GradientPair(
            dark:  Color(lightHex: "#3F95EF", darkHex: "#1E3A6E"),
            light: Color(lightHex: "#7DB8F8", darkHex: "#3D5C8E")
        )
        static let mustard    = GradientPair(dark: Color(hex: "#C99728"), light: Color(hex: "#F4D080"))
        static let crimson    = GradientPair(dark: Color(hex: "#A22147"), light: Color(hex: "#DC5275"))
        static let wine       = GradientPair(dark: Color(hex: "#5F2240"), light: Color(hex: "#A24471"))

        static let palette: [GradientPair] = [primary]

        static func forIndex(_ index: Int) -> GradientPair {
            palette[index % palette.count]
        }

        static func forSubject(_ subject: Subject) -> GradientPair {
            let hash = subject.id.unicodeScalars.reduce(0) { $0 &+ Int($1.value) }
            return palette[abs(hash) % palette.count]
        }
    }
}

struct SoftShadow: ViewModifier {
    func body(content: Content) -> some View {
        content.shadow(color: Color.black.opacity(0.06), radius: 16, x: 0, y: 4)
    }
}

extension View {
    func softShadow() -> some View { modifier(SoftShadow()) }
}
