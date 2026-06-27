import SwiftUI

struct GravityFlipMenuView: View {
    let bestScore: Int
    let onPlay: () -> Void

    @State private var glowPulse = false
    @State private var bobPhase = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 6) {
                Text("GRAVITY")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .tracking(6)
                    .foregroundStyle(.pink.opacity(0.85))

                Text("FLIP")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.pink, .purple, .cyan], startPoint: .leading, endPoint: .trailing)
                    )
                    .shadow(color: .pink.opacity(glowPulse ? 0.55 : 0.2), radius: glowPulse ? 18 : 8)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glowPulse)
            }
            .frame(height: 90)

            Text("Hold or tap to fly up.\nRelease to fall through the gates.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 36)
                .padding(.top, 20)

            demoScene
                .padding(.top, 28)

            Button(action: onPlay) {
                HStack(spacing: 10) {
                    Image(systemName: "arrow.up.arrow.down.circle.fill")
                    Text("LAUNCH")
                        .font(.headline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                )
                .foregroundStyle(.white)
                .shadow(color: .pink.opacity(0.4), radius: 14, y: 8)
            }
            .buttonStyle(GravityFlipPressableStyle())
            .padding(.horizontal, 24)
            .padding(.top, 32)

            if bestScore > 0 {
                Text("Best run: \(bestScore) gates")
                    .font(.subheadline.bold())
                    .foregroundStyle(.mint)
                    .padding(.top, 20)
            }

            Spacer()
        }
        .onAppear {
            glowPulse = true
            withAnimation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true)) {
                bobPhase = true
            }
        }
    }

    private var demoScene: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(.white.opacity(0.04))
                .frame(width: 220, height: 140)
                .overlay {
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .strokeBorder(.white.opacity(0.12), lineWidth: 1)
                }

            HStack(spacing: 36) {
                gatePreview(gapY: bobPhase ? 0.35 : 0.65)
                gatePreview(gapY: bobPhase ? 0.62 : 0.38)
            }

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white, .cyan, .purple.opacity(0.2)],
                        center: .center,
                        startRadius: 0,
                        endRadius: 18
                    )
                )
                .frame(width: 28, height: 28)
                .shadow(color: .cyan.opacity(0.8), radius: 10)
                .offset(x: -72, y: bobPhase ? -24 : 24)
                .animation(.easeInOut(duration: 1.1).repeatForever(autoreverses: true), value: bobPhase)
        }
        .frame(height: 150)
    }

    private func gatePreview(gapY: CGFloat) -> some View {
        ZStack {
            VStack(spacing: 0) {
                Rectangle()
                    .fill(LinearGradient(colors: [.purple.opacity(0.8), .pink.opacity(0.5)], startPoint: .top, endPoint: .bottom))
                    .frame(height: 70 * gapY)
                Spacer(minLength: 26)
                Rectangle()
                    .fill(LinearGradient(colors: [.pink.opacity(0.5), .purple.opacity(0.8)], startPoint: .top, endPoint: .bottom))
            }
            .frame(width: 28, height: 110)
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
    }
}

private struct GravityFlipPressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
