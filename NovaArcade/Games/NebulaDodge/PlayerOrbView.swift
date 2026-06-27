import SwiftUI

struct PlayerOrbView: View {
    let pulse: CGFloat

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.cyan.opacity(0.5), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 44
                    )
                )
                .frame(width: 88, height: 88)
                .blur(radius: 6)

            Circle()
                .stroke(
                    AngularGradient(
                        colors: [.cyan, .blue, .purple, .mint, .cyan],
                        center: .center
                    ),
                    lineWidth: 3
                )
                .frame(width: 42, height: 42)
                .rotationEffect(.degrees(pulse * 30))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white, .cyan, .blue.opacity(0.6)],
                        center: .init(x: 0.35, y: 0.35),
                        startRadius: 0,
                        endRadius: 22
                    )
                )
                .frame(width: 38, height: 38)
                .shadow(color: .cyan.opacity(0.9), radius: 12)
                .scaleEffect(pulse)
        }
    }
}
