import SwiftUI

struct NebulaSignalView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var engine = NebulaSignalEngine()
    @State private var showQuitAlert = false

    var body: some View {
        ZStack {
            NebulaBackground(intensity: engine.phase == .menu ? 0.5 : 0.9)
                .ignoresSafeArea()
                .offset(shakeOffset)

            VStack(spacing: 0) {
                if engine.phase != .menu {
                    NebulaSignalHUD(
                        score: engine.score,
                        bestScore: engine.bestScore,
                        statusMessage: engine.statusMessage
                    )
                }

                Spacer()

                if engine.phase != .menu {
                    GeometryReader { geo in
                        let centers = SignalOrbLayout.centers(in: geo.size)
                        ZStack {
                            NebulaSignalParticleView(
                                particles: engine.particles,
                                centers: centers
                            )
                            NebulaSignalOrbPadView(
                                highlightedOrb: engine.highlightedOrb,
                                isInteractive: engine.phase == .playerInput
                            ) { index in
                                engine.tapOrb(index)
                            }
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)
                    .padding(.horizontal, 12)
                }

                Spacer()
            }

            if engine.phase == .menu {
                NebulaSignalMenuView(bestScore: engine.bestScore) {
                    engine.startGame()
                }
            }

            if engine.phase == .gameOver {
                NebulaSignalGameOverView(
                    score: engine.score,
                    bestScore: engine.bestScore,
                    isNewBest: engine.achievedNewBest,
                    onRetry: {
                        SoundManager.shared.playRetry()
                        engine.startGame()
                    },
                    onMenu: {
                        SoundManager.shared.playMenuReturn()
                        engine.returnToMenu()
                    }
                )
                .id(engine.gameOverID)
            }

            if engine.flashOpacity > 0 {
                Color.cyan
                    .opacity(engine.flashOpacity * 0.4)
                    .blendMode(.plusLighter)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }
        }
        .timelineUpdate { delta in
            engine.update(delta: delta)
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

    private var shakeOffset: CGSize {
        let intensity = engine.shakeIntensity
        guard intensity > 0.5 else { return .zero }
        return CGSize(width: sin(Date().timeIntervalSinceReferenceDate * 48) * intensity, height: 0)
    }
}

private extension View {
    func timelineUpdate(_ onUpdate: @escaping (TimeInterval) -> Void) -> some View {
        timelineUpdate(interval: 1 / 60, onUpdate: onUpdate)
    }

    func timelineUpdate(interval: TimeInterval, onUpdate: @escaping (TimeInterval) -> Void) -> some View {
        TimelineView(.animation(minimumInterval: interval)) { timeline in
            self.onChange(of: timeline.date) { oldDate, newDate in
                let delta = newDate.timeIntervalSince(oldDate)
                onUpdate(min(delta, 1 / 30))
            }
        }
    }
}

#Preview {
    NebulaSignalView()
}
