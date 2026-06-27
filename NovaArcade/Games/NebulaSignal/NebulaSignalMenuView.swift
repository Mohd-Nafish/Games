import SwiftUI

struct NebulaSignalMenuView: View {
    let bestScore: Int
    let onPlay: () -> Void

    @State private var glowPulse = false
    @State private var demoOrb = 0

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 6) {
                Text("NEBULA")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .tracking(6)
                    .foregroundStyle(.mint.opacity(0.85))

                Text("SIGNAL")
                    .font(.system(size: 44, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .mint, .purple], startPoint: .leading, endPoint: .trailing)
                    )
                    .shadow(color: .cyan.opacity(glowPulse ? 0.55 : 0.2), radius: glowPulse ? 18 : 8)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glowPulse)
            }
            .frame(height: 90)

            Text("Memory challenge.\nWatch the orbs, then repeat the sequence.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 36)
                .padding(.top, 20)

            demoOrbs
                .padding(.top, 28)

            Button(action: onPlay) {
                HStack(spacing: 10) {
                    Image(systemName: "brain.head.profile")
                    Text("START")
                        .font(.headline.bold())
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                    in: RoundedRectangle(cornerRadius: 20, style: .continuous)
                )
                .foregroundStyle(.white)
                .shadow(color: .cyan.opacity(0.4), radius: 14, y: 8)
            }
            .buttonStyle(NebulaSignalPressableStyle())
            .padding(.horizontal, 24)
            .padding(.top, 32)

            if bestScore > 0 {
                Text("Best sequence: \(bestScore)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.mint)
                    .padding(.top, 20)
            }

            Spacer()
        }
        .onAppear {
            glowPulse = true
            Timer.scheduledTimer(withTimeInterval: 0.7, repeats: true) { _ in
                demoOrb = (demoOrb + 1) % 4
            }
        }
    }

    private var demoOrbs: some View {
        HStack(spacing: 14) {
            ForEach(SignalOrbStyle.all) { orb in
                Circle()
                    .fill(Color(hue: orb.hue, saturation: 0.8, brightness: 1).opacity(demoOrb == orb.id ? 0.95 : 0.25))
                    .frame(width: demoOrb == orb.id ? 34 : 24, height: demoOrb == orb.id ? 34 : 24)
                    .shadow(color: Color(hue: orb.hue, saturation: 0.9, brightness: 1).opacity(demoOrb == orb.id ? 0.8 : 0), radius: 10)
                    .animation(.spring(response: 0.3, dampingFraction: 0.65), value: demoOrb)
            }
        }
        .frame(height: 40)
    }
}

private struct NebulaSignalPressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
