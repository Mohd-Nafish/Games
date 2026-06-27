import SwiftUI

struct GravityFlipView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var engine = GravityFlipEngine()
    @State private var showQuitAlert = false

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                NebulaBackground(intensity: engine.phase == .playing ? 1 : 0.55)
                    .ignoresSafeArea()

                TimelineView(.animation(minimumInterval: 1 / 60)) { timeline in
                    gameCanvas(size: proxy.size)
                        .offset(shakeOffset(at: timeline.date))
                        .onChange(of: timeline.date) { oldDate, newDate in
                            let delta = min(newDate.timeIntervalSince(oldDate), 1 / 30)
                            engine.update(delta: delta)
                        }
                }
                .ignoresSafeArea()

                if engine.flashOpacity > 0 {
                    Color.pink
                        .opacity(engine.flashOpacity * 0.35)
                        .blendMode(.plusLighter)
                        .ignoresSafeArea()
                        .allowsHitTesting(false)
                }

                VStack(spacing: 0) {
                    if engine.phase == .playing {
                        GravityFlipHUD(
                            score: engine.score,
                            bestScore: engine.bestScore,
                            speed: engine.scrollSpeed
                        )
                    }
                    Spacer()
                }
                .allowsHitTesting(false)

                if engine.phase == .menu {
                    GravityFlipMenuView(bestScore: engine.bestScore) {
                        engine.canvasSize = proxy.size
                        engine.startGame()
                    }
                }

                if engine.phase == .gameOver {
                    GravityFlipGameOverView(
                        score: engine.score,
                        bestScore: engine.bestScore,
                        isNewBest: engine.achievedNewBest,
                        onRetry: {
                            SoundManager.shared.playRetry()
                            engine.canvasSize = proxy.size
                            engine.startGame()
                        },
                        onMenu: {
                            SoundManager.shared.playMenuReturn()
                            engine.returnToMenu()
                        }
                    )
                    .id(engine.gameOverID)
                }

                if engine.phase == .playing {
                    Color.clear
                        .contentShape(Rectangle())
                        .ignoresSafeArea()
                        .gesture(thrustGesture)
                }
            }
            .onAppear {
                engine.canvasSize = proxy.size
            }
            .onChange(of: proxy.size) { _, newSize in
                engine.canvasSize = newSize
            }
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

    private var thrustGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { _ in
                engine.beginThrust()
            }
            .onEnded { _ in
                engine.endThrust()
            }
    }

    private func shakeOffset(at date: Date) -> CGSize {
        let intensity = engine.shakeIntensity
        guard intensity > 0.5 else { return .zero }
        let time = date.timeIntervalSinceReferenceDate
        return CGSize(width: sin(time * 48) * intensity, height: 0)
    }

    private func gameCanvas(size: CGSize) -> some View {
        Canvas { context, canvasSize in
            drawBarriers(context: &context, size: canvasSize)
            drawTrail(context: &context)
            drawPlayer(context: &context)
            drawPulses(context: &context)
            drawParticles(context: &context)
        }
        .allowsHitTesting(false)
    }

    private func drawBarriers(context: inout GraphicsContext, size: CGSize) {
        for barrier in engine.barriers {
            let gapTop = barrier.gapCenterY - barrier.gapHeight / 2
            let gapBottom = barrier.gapCenterY + barrier.gapHeight / 2

            let topRect = CGRect(x: barrier.x, y: 0, width: barrier.width, height: gapTop)
            let bottomRect = CGRect(
                x: barrier.x,
                y: gapBottom,
                width: barrier.width,
                height: size.height - gapBottom
            )

            for rect in [topRect, bottomRect] {
                let path = Path(roundedRect: rect, cornerRadius: 8)
                context.fill(
                    path,
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(hue: 0.78, saturation: 0.85, brightness: 0.95).opacity(0.95),
                            Color(hue: 0.88, saturation: 0.8, brightness: 0.55).opacity(0.85)
                        ]),
                        startPoint: CGPoint(x: rect.minX, y: rect.minY),
                        endPoint: CGPoint(x: rect.maxX, y: rect.maxY)
                    )
                )
                context.stroke(path, with: .color(.white.opacity(0.25)), lineWidth: 1.5)
            }

            let glowRect = CGRect(
                x: barrier.x - 4,
                y: gapTop - 2,
                width: barrier.width + 8,
                height: barrier.gapHeight + 4
            )
            context.stroke(
                Path(roundedRect: glowRect, cornerRadius: 10),
                with: .color(.cyan.opacity(0.18)),
                lineWidth: 2
            )
        }
    }

    private func drawTrail(context: inout GraphicsContext) {
        guard engine.trail.count > 1 else { return }
        var path = Path()
        path.move(to: engine.trail[0])
        for point in engine.trail.dropFirst() {
            path.addLine(to: point)
        }
        context.stroke(
            path,
            with: .linearGradient(
                Gradient(colors: [.cyan.opacity(0.02), .cyan.opacity(0.45)]),
                startPoint: engine.trail.first ?? .zero,
                endPoint: engine.trail.last ?? .zero
            ),
            style: StrokeStyle(lineWidth: 10, lineCap: .round, lineJoin: .round)
        )
    }

    private func drawPlayer(context: inout GraphicsContext) {
        let center = CGPoint(x: engine.playerX, y: engine.playerY)
        let glow = CGRect(
            x: center.x - engine.playerRadius * 1.8,
            y: center.y - engine.playerRadius * 1.8,
            width: engine.playerRadius * 3.6,
            height: engine.playerRadius * 3.6
        )
        context.fill(
            Path(ellipseIn: glow),
            with: .radialGradient(
                Gradient(colors: [.cyan.opacity(0.35), .clear]),
                center: center,
                startRadius: 0,
                endRadius: engine.playerRadius * 2
            )
        )

        let body = CGRect(
            x: center.x - engine.playerRadius,
            y: center.y - engine.playerRadius,
            width: engine.playerRadius * 2,
            height: engine.playerRadius * 2
        )
        let thrustColors: [Color] = engine.isThrusting
            ? [.white, .yellow, .cyan]
            : [.white, .cyan, .purple.opacity(0.5)]
        context.fill(
            Path(ellipseIn: body),
            with: .radialGradient(
                Gradient(colors: thrustColors),
                center: CGPoint(x: center.x - 4, y: center.y - (engine.isThrusting ? 8 : 4)),
                startRadius: 0,
                endRadius: engine.playerRadius * 1.4
            )
        )

        if engine.isThrusting {
            let flame = CGRect(x: center.x - 6, y: center.y + engine.playerRadius - 4, width: 12, height: 18)
            context.fill(
                Path(ellipseIn: flame),
                with: .radialGradient(
                    Gradient(colors: [.white.opacity(0.9), .pink.opacity(0.5), .clear]),
                    center: CGPoint(x: center.x, y: center.y + engine.playerRadius + 6),
                    startRadius: 0,
                    endRadius: 16
                )
            )
        }
    }

    private func drawPulses(context: inout GraphicsContext) {
        for pulse in engine.pulses {
            let rect = CGRect(
                x: pulse.x - pulse.radius,
                y: pulse.y - pulse.radius,
                width: pulse.radius * 2,
                height: pulse.radius * 2
            )
            context.stroke(
                Path(ellipseIn: rect),
                with: .color(.white.opacity(Double(pulse.life) * 0.5)),
                lineWidth: 3
            )
        }
    }

    private func drawParticles(context: inout GraphicsContext) {
        for particle in engine.particles {
            let alpha = max(0, particle.life)
            let rect = CGRect(
                x: particle.x - particle.size / 2,
                y: particle.y - particle.size / 2,
                width: particle.size,
                height: particle.size
            )
            context.fill(
                Path(ellipseIn: rect),
                with: .color(Color(hue: particle.hue, saturation: 0.85, brightness: 1).opacity(alpha))
            )
        }
    }
}

#Preview {
    GravityFlipView()
}
