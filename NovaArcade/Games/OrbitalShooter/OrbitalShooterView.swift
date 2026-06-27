import SwiftUI

struct OrbitalShooterView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var engine = OrbitalShooterEngine()
    @State private var showQuitAlert = false

    var body: some View {
        ZStack {
            gameWorld
                .ignoresSafeArea()

            if engine.flashOpacity > 0 {
                Color.orange
                    .opacity(engine.flashOpacity * 0.55)
                    .blendMode(.plusLighter)
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 0) {
                if engine.phase == .playing {
                    OrbitalShooterHUD(
                        score: engine.score,
                        combo: engine.combo,
                        bestScore: engine.bestScore,
                        lives: engine.lives,
                        wave: engine.wave
                    )
                    .transaction { transaction in
                        transaction.animation = nil
                    }
                }
                Spacer()
            }

            if engine.phase == .menu {
                OrbitalShooterMenuView(bestScore: engine.bestScore) {
                    engine.startGame()
                }
            }

            if engine.phase == .gameOver {
                OrbitalShooterGameOverView(
                    score: engine.score,
                    bestScore: engine.bestScore,
                    wave: engine.wave,
                    isNewBest: engine.achievedNewBest,
                    onRetry: {
                        SoundManager.shared.playRetry()
                        engine.startGame()
                    },
                    onMenu: {
                        SoundManager.shared.playMenuReturn()
                        engine.returnToMenu()
                        dismiss()
                    }
                )
                .id(engine.gameOverID)
            }
        }
        .contentShape(Rectangle())
        .gesture(dragGesture)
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
                OrbitalShooterBackground(intensity: engine.phase == .playing ? 1 : 0.55)

                TimelineView(.animation(minimumInterval: 1 / 60)) { timeline in
                    gameLayer(size: size, date: timeline.date)
                        .offset(shakeOffset(at: timeline.date))
                        .opacity(engine.phase == .gameOver ? 0.25 : 1)
                        .blur(radius: engine.phase == .gameOver ? 6 : 0)
                }

                if engine.phase != .gameOver {
                    OrbitalShooterParticleView(
                        particles: engine.particles,
                        shockRings: engine.shockRings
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
        let player = CGPoint(x: engine.playerX * size.width, y: size.height - engine.playerYInset)

        ZStack {
            ForEach(engine.enemies) { enemy in
                ShooterEnemyView(enemy: enemy)
                    .position(x: enemy.x, y: enemy.y)
            }

            ForEach(engine.bullets) { bullet in
                LaserBoltView()
                    .position(x: bullet.x, y: bullet.y)
            }

            if engine.phase == .playing {
                PlayerCannonView(pulse: engine.corePulse, isFiring: engine.isFiring)
                    .position(player)
            }
        }
        .onChange(of: date) { _, newDate in
            engine.update(date: newDate, size: size)
        }
    }

    private func shakeOffset(at date: Date) -> CGSize {
        let intensity = engine.shakeIntensity
        guard intensity > 0.5 else { return .zero }

        let time = date.timeIntervalSinceReferenceDate
        return CGSize(
            width: sin(time * 48) * intensity,
            height: cos(time * 41) * intensity * 0.6
        )
    }

    private var dragGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                guard engine.phase == .playing, engine.canvasSize.width > 0 else { return }
                let normalized = value.location.x / engine.canvasSize.width
                engine.setPlayerPosition(normalizedX: normalized, size: engine.canvasSize)
                engine.beginFiring()
            }
            .onEnded { _ in
                engine.stopFiring()
            }
    }
}

// MARK: - Subviews

private struct PlayerCannonView: View {
    let pulse: CGFloat
    let isFiring: Bool

    var body: some View {
        ZStack {
            Circle()
                .fill(
                    RadialGradient(
                        colors: [.orange.opacity(0.5), .red.opacity(0.15), .clear],
                        center: .center,
                        startRadius: 0,
                        endRadius: 40
                    )
                )
                .frame(width: 80, height: 80)
                .scaleEffect(pulse)

            Circle()
                .fill(
                    LinearGradient(colors: [.orange, .red], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 36, height: 36)
                .shadow(color: .orange.opacity(0.7), radius: 10)

            Capsule()
                .fill(
                    LinearGradient(colors: [.yellow, .orange], startPoint: .leading, endPoint: .trailing)
                )
                .frame(width: 8, height: 22)
                .offset(y: -24)
                .opacity(isFiring ? 1 : 0.75)

            if isFiring {
                Capsule()
                    .fill(.yellow.opacity(0.35))
                    .frame(width: 4, height: 36)
                    .offset(y: -42)
                    .blur(radius: 2)
            }
        }
    }
}

private struct LaserBoltView: View {
    var body: some View {
        ZStack {
            Capsule()
                .fill(.yellow.opacity(0.3))
                .frame(width: 6, height: 18)
                .blur(radius: 2)
            Capsule()
                .fill(
                    LinearGradient(colors: [.white, .yellow, .orange], startPoint: .top, endPoint: .bottom)
                )
                .frame(width: 3, height: 14)
        }
    }
}

private struct ShooterEnemyView: View {
    let enemy: ShooterEnemy

    var body: some View {
        ZStack {
            Circle()
                .fill(Color(hue: enemy.hue, saturation: 0.7, brightness: 0.9).opacity(0.25))
                .frame(width: enemy.radius * 2.4, height: enemy.radius * 2.4)
                .blur(radius: 6)

            Image(systemName: "hexagon.fill")
                .font(.system(size: enemy.radius * 1.6))
                .foregroundStyle(
                    LinearGradient(
                        colors: [
                            Color(hue: enemy.hue, saturation: 0.8, brightness: 1),
                            Color(hue: enemy.hue + 0.05, saturation: 0.9, brightness: 0.7)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .shadow(color: Color(hue: enemy.hue, saturation: 0.8, brightness: 1).opacity(0.5), radius: 8)
        }
    }
}

#Preview {
    OrbitalShooterView()
}
