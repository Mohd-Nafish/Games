import SwiftUI

struct MenuScreenView: View {
    let bestScore: Int
    let onPlay: () -> Void

    @Bindable private var sounds = SoundManager.shared
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var glowPulse = false
    @State private var debris: [MenuDebris] = []

    var body: some View {
        GeometryReader { proxy in
            TimelineView(.animation(minimumInterval: reduceMotion ? 60 : 1 / 30)) { timeline in
                let time = timeline.date.timeIntervalSinceReferenceDate

                ZStack {
                    ambientDebris(time: time)

                    VStack(spacing: 0) {
                        HStack {
                            Spacer()
                            soundToggle
                        }
                        .padding(.top, proxy.safeAreaInsets.top + 4)
                        .padding(.horizontal, 4)

                        Spacer()

                        titleBlock
                            .padding(.vertical, 8)

                        Text("Drag to dodge cosmic debris.\nChain near misses for combos.")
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

                        demoOrb(time: time)
                            .padding(.bottom, max(proxy.safeAreaInsets.bottom, 24) + 16)
                    }
                    .padding(.horizontal, 24)
                }
                .onChange(of: timeline.date) { _, _ in
                    tickDebris(screenHeight: proxy.size.height, screenWidth: proxy.size.width)
                }
            }
        }
        .onAppear {
            if debris.isEmpty {
                debris = MenuDebris.initialSet()
            }
            sounds.startAmbient()
            guard !reduceMotion else { return }
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                glowPulse = true
            }
        }
    }

    private var soundToggle: some View {
        Button {
            sounds.isEnabled.toggle()
            if sounds.isEnabled {
                sounds.startAmbient()
            }
        } label: {
            Image(systemName: sounds.isEnabled ? "speaker.wave.2.fill" : "speaker.slash.fill")
                .font(.body.weight(.semibold))
                .foregroundStyle(.white.opacity(0.85))
                .frame(width: 44, height: 44)
                .background(.white.opacity(0.1), in: Circle())
        }
        .buttonStyle(.plain)
    }

    private var titleBlock: some View {
        VStack(spacing: 0) {
            Text("NEBULA")
                .font(.system(size: 56, weight: .black, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.cyan, .blue, .purple, .pink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .cyan.opacity(glowPulse ? 0.7 : 0.25), radius: glowPulse ? 22 : 8)
                .padding(.top, 20)

            Text("DODGE")
                .font(.system(size: 56, weight: .black, design: .rounded))
                .foregroundStyle(.white)
                .shadow(color: .white.opacity(0.25), radius: 12)
                .offset(y: -14)
                .padding(.bottom, 8)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var playButton: some View {
        Button(action: onPlay) {
            ZStack {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.mint, .cyan, .blue],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 240, height: 60)
                    .shadow(color: .cyan.opacity(glowPulse ? 0.75 : 0.35), radius: glowPulse ? 28 : 14, y: 8)
                    .scaleEffect(glowPulse ? 1.03 : 1)

                Capsule()
                    .strokeBorder(.white.opacity(0.35), lineWidth: 1.5)
                    .frame(width: 240, height: 60)

                Text("PLAY")
                    .font(.title2.bold())
                    .foregroundStyle(.black)
            }
        }
        .buttonStyle(MenuPressStyle())
    }

    private var bestScorePill: some View {
        HStack(spacing: 8) {
            Image(systemName: "trophy.fill")
                .foregroundStyle(.yellow)
            Text("Best Score")
                .foregroundStyle(.white.opacity(0.65))
            Text("\(bestScore)")
                .font(.title3.bold())
                .foregroundStyle(.mint)
        }
        .font(.subheadline)
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background {
            Capsule()
                .fill(.black.opacity(0.45))
                .overlay {
                    Capsule().strokeBorder(.white.opacity(0.15), lineWidth: 1)
                }
        }
    }

    private func demoOrb(time: TimeInterval) -> some View {
        let bob = reduceMotion ? 0 : sin(time * 2.2) * 4
        return ZStack {
            Circle()
                .fill(.cyan.opacity(0.2))
                .frame(width: 56, height: 56)
                .blur(radius: 6)

            Circle()
                .stroke(
                    AngularGradient(colors: [.cyan, .blue, .purple, .cyan], center: .center),
                    lineWidth: 2.5
                )
                .frame(width: 36, height: 36)
                .rotationEffect(.degrees(time * 40))

            Circle()
                .fill(
                    RadialGradient(
                        colors: [.white, .cyan],
                        center: .init(x: 0.35, y: 0.35),
                        startRadius: 0,
                        endRadius: 18
                    )
                )
                .frame(width: 32, height: 32)
        }
        .offset(y: bob)
        .opacity(0.85)
    }

    private func ambientDebris(time: TimeInterval) -> some View {
        ZStack {
            ForEach(debris) { item in
                Circle()
                    .fill(Color(hue: item.hue, saturation: 0.8, brightness: 0.9).opacity(0.35))
                    .frame(width: item.size, height: item.size)
                    .blur(radius: 1)
                    .position(x: item.x, y: item.y)
                    .rotationEffect(.degrees(item.rotation))
            }
        }
        .allowsHitTesting(false)
    }

    private func tickDebris(screenHeight: CGFloat, screenWidth: CGFloat) {
        guard !reduceMotion else { return }
        for index in debris.indices {
            debris[index].y += debris[index].speed / 30
            debris[index].rotation += debris[index].spin / 30
            if debris[index].y > screenHeight + 40 {
                debris[index] = MenuDebris.spawn(width: screenWidth)
            }
        }
    }
}

private struct MenuDebris: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var size: CGFloat
    var speed: CGFloat
    var rotation: Double
    var spin: Double
    var hue: Double

    static func initialSet(width: CGFloat = 400) -> [MenuDebris] {
        (0..<8).map { _ in spawn(width: width, y: CGFloat.random(in: -200...800)) }
    }

    static func spawn(width: CGFloat, y: CGFloat? = nil) -> MenuDebris {
        MenuDebris(
            x: CGFloat.random(in: 40...(max(width - 40, 80))),
            y: y ?? -30,
            size: CGFloat.random(in: 8...22),
            speed: CGFloat.random(in: 0.8...2.2),
            rotation: Double.random(in: 0...360),
            spin: Double.random(in: -30...30),
            hue: Double.random(in: 0...1)
        )
    }
}

private struct MenuPressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    ZStack {
        NebulaBackground(intensity: 0.5)
        MenuScreenView(bestScore: 182, onPlay: {})
    }
    .ignoresSafeArea()
}
