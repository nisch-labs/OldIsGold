import SwiftUI

struct StepDots: View {
    let total: Int
    let active: Int

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<total, id: \.self) { i in
                Capsule()
                    .fill(i == active ? DS.Palette.blue : DS.Palette.ink300)
                    .frame(width: i == active ? 22 : 7, height: 7)
                    .animation(.spring(response: 0.35, dampingFraction: 0.85), value: active)
            }
        }
    }
}
