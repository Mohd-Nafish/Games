import SwiftUI

struct OrbitalShooterMenuView: View {
    let bestScore: Int
    let onPlay: () -> Void

    @Bindable private var sounds = SoundManager.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glowPulse = false

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: reduceMotion ? 60 : 1 / 30)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate

                ZStack {
                    VStack(spacing: 0) {
                        HStack {
                            Spacer()
                            soundToggle
                        }
                        .padding(.top, proxy.safeAreaInsets.top + 4)

                        Spacer()

                        titleBlock
                            .padding(.vertical, 8)

                        Text("Drag left or right to move.\nHold to fire straight up.")
                            .font(.subheadline)
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white.opacity(0.7))
                            .padding(.horizontal, 36)
                            .padding(.top, 20)

                        playButton
                            .padding(.top, 36)

                        if bestScore > 0 {
                            bestScorePill
                                .padding(.top, 20)
                        }

                        Spacer()

                        tankDemo(time: time)
                            .padding(.bottom, max(proxy.safeAreaInsets.bottom, 24) + 16)
                    }
                    .padding(.horizontal, 24)
                }
            }
        }
        .onAppear {
            glowPulse = true
            if sounds.isEnabled {
                SoundManager.shared.startAmbient()
            }
        }
    }

    private var titleBlock: some View {
        VStack(spacing: 6) {
            Text("ORBITAL")
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .tracking(6)
                .foregroundStyle(.orange.opacity(0.8))

            Text("SHOOTER")
                .font(.system(size: 48, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.orange, .red, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .orange.opacity(glowPulse ? 0.6 : 0.2), radius: glowPulse ? 20 : 8)
                .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glowPulse)
        }
        .frame(height: 90)
    }

    private var playButton: some View {
        Button(action: onPlay) {
            HStack(spacing: 10) {
                Image(systemName: "scope")
                Text("ENGAGE")
                    .font(.headline.bold())
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 18)
            .background(
                LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 20, style: .continuous)
            )
            .foregroundStyle(.white)
            .shadow(color: .orange.opacity(0.45), radius: 16, y: 8)
        }
        .buttonStyle(OrbitalPressableStyle())
    }

    private var bestScorePill: some View {
        HStack(spacing: 6) {
            Image(systemName: "trophy.fill")
                .foregroundStyle(.yellow)
            Text("Best: \(bestScore)")
                .font(.subheadline.bold())
                .foregroundStyle(.white.opacity(0.75))
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(.white.opacity(0.08), in: Capsule())
    }

    private var soundToggle: some View {
        Button {
            sounds.isEnabled.toggle()
            if sounds.isEnabled {
                SoundManager.shared.startAmbient()
            } else {
                SoundManager.shared.stopAmbient()
            }
        } label: {
            Image(systemName: sounds.isEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .font(.body)
                .foregroundStyle(.white.opacity(0.7))
                .padding(10)
                .background(.white.opacity(0.1), in: Circle())
        }
    }

    private func tankDemo(time: TimeInterval) -> some View {
        let offsetX = sin(time * 1.5) * 42

        return ZStack {
            Capsule()
                .fill(.yellow.opacity(0.25))
                .frame(width: 4, height: 28)
                .offset(x: offsetX, y: -34)

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.orange, .red.opacity(0.3), .clear],
                            center: .center,
                            startRadius: 0,
                            endRadius: 28
                        )
                    )
                    .frame(width: 44, height: 44)

                Capsule()
                    .fill(
                        LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                    )
                    .frame(width: 7, height: 18)
                    .offset(y: -22)
            }
            .offset(x: offsetX)
        }
        .frame(height: 100)
    }
}

private struct OrbitalPressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}
