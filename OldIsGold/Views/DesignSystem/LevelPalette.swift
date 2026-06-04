import SwiftUI

struct AccentPair: Hashable {
    let solid: Color
    let soft: Color
}

struct GradientPair: Hashable {
    let dark: Color
    let light: Color

    var linear: LinearGradient {
        LinearGradient(
            colors: [dark, light],
            startPoint: .topTrailing,
            endPoint: .bottomLeading
        )
    }
}
