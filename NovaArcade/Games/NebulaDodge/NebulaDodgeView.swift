import SwiftUI

struct NebulaDodgeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var engine = GameEngine()
    @State private var shakeOffset: CGSize = .zero
    @State private var showQuitAlert = false

    var body: some View {
        ZStack {
            gameWorld
                .ignoresSafeArea()
                .offset(shakeOffset)

            VStack(spacing: 0) {
                if engine.phase == .playing {
                    GameHUD(
                        score: engine.score,
                        combo: engine.combo,
                        bestScore: engine.bestScore,
                        gameTime: engine.gameTime
                    )
                }
                Spacer()
            }

            if engine.phase == .menu {
                MenuScreenView(bestScore: engine.bestScore) {
                    engine.startGame(size: engine.canvasSize)
                }
            }

            if engine.phase == .gameOver {
                GameOverOverlay(
                    score: engine.score,
                    bestScore: engine.bestScore,
                    isNewBest: engine.achievedNewBest,
                        onRetry: {
                            SoundManager.shared.playRetry()
                            engine.startGame(size: engine.canvasSize)
                        },
                    onMenu: {
                        engine.returnToMenu()
                        dismiss()
                    }
                )
                .id(engine.gameOverID)
            }

            Color.white
                .opacity(engine.flashOpacity)
                .ignoresSafeArea()
                .allowsHitTesting(false)
        }
        .contentShape(Rectangle())
        .gesture(dragGesture)
        .onChange(of: engine.shakeIntensity) { _, intensity in
            guard intensity > 0.5 else {
                shakeOffset = .zero
                return
            }
            shakeOffset = CGSize(
                width: CGFloat.random(in: -intensity...intensity),
                height: CGFloat.random(in: -intensity...intensity)
            )
        }
        .preferredColorScheme(.dark)
        .gameQuitToolbar(
            isVisible: true,
            requiresConfirmation: engine.phase != .menu,
            showQuitAlert: $showQuitAlert,
            onQuit: quitToArcade
        )
    }

    private func quitToArcade() {
        SoundManager.shared.stopAmbient()
        if engine.phase != .menu {
            engine.returnToMenu()
        }
        dismiss()
    }

    private var gameWorld: some View {
        GeometryReader { proxy in
            let size = proxy.size

            ZStack {
                NebulaBackground(intensity: engine.phase == .playing ? 1 : 0.55)

                TimelineView(.animation(minimumInterval: 1 / 60)) { timeline in
                    gameLayer(size: size, date: timeline.date)
                        .opacity(engine.phase == .gameOver ? 0.25 : 1)
                        .blur(radius: engine.phase == .gameOver ? 6 : 0)
                }

                if engine.phase != .gameOver {
                    ParticleFieldView(
                        particles: engine.particles,
                        shockwaves: engine.shockwaves,
                        floatingTexts: engine.floatingTexts
                    )
                }
            }
            .onAppear {
                engine.canvasSize = size
            }
            .onChange(of: size) { _, newSize in
                engine.canvasSize = newSize
            }
        }
    }

    @ViewBuilder
    private func gameLayer(size: CGSize, date: Date) -> some View {
        ZStack {
            ForEach(engine.enemies) { enemy in
                EnemyView(enemy: enemy)
                    .position(x: enemy.x, y: enemy.y)
            }

            if engine.phase == .playing {
                PlayerOrbView(pulse: engine.playerPulse)
                    .position(x: engine.playerX * size.width, y: size.height - engine.playerYInset)
            }
        }
        .onChange(of: date) { _, newDate in
            engine.update(date: newDate, size: size)
        }
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard engine.phase == .playing, engine.canvasSize.width > 0 else { return }
                let normalized = value.location.x / engine.canvasSize.width
                engine.setPlayerPosition(normalizedX: normalized, size: engine.canvasSize)
            }
    }
}

private struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}

#Preview {
    NebulaDodgeView()
}
