import SwiftUI

@Observable
@MainActor
final class GravityFlipEngine {
    var phase: GravityFlipPhase = .menu
    var score = 0
    var bestScore = UserDefaults.standard.integer(forKey: "gravityFlipBestScore")
    var achievedNewBest = false
    var gameOverID = 0

    var playerY: CGFloat = 0
    var playerVY: CGFloat = 0
    var isThrusting = false
    var barriers: [GravityBarrier] = []
    var particles: [GravityParticle] = []
    var pulses: [GravityFlipPulse] = []
    var flashOpacity: Double = 0
    var shakeIntensity: CGFloat = 0
    var scrollSpeed: CGFloat = 220
    var canvasSize: CGSize = .zero
    var trail: [CGPoint] = []

    private var gameTime: TimeInterval = 0
    private var nextBarrierX: CGFloat = 0

    let playerXRatio: CGFloat = 0.28
    let playerRadius: CGFloat = 17
    private let gravity: CGFloat = 1050
    private let liftSpeed: CGFloat = 420

    var playerX: CGFloat {
        canvasSize.width * playerXRatio
    }

    func startGame() {
        score = 0
        achievedNewBest = false
        playerVY = 0
        isThrusting = false
        barriers.removeAll()
        particles.removeAll()
        pulses.removeAll()
        trail.removeAll()
        flashOpacity = 0
        shakeIntensity = 0
        scrollSpeed = 220
        gameTime = 0
        nextBarrierX = 0
        phase = .playing
        playerY = canvasSize.height > 0 ? canvasSize.height * 0.5 : 400
        seedInitialBarriers()
        SoundManager.shared.playStart()
        GameHaptics.medium()
    }

    func returnToMenu() {
        phase = .menu
        isThrusting = false
        barriers.removeAll()
        particles.removeAll()
        pulses.removeAll()
        trail.removeAll()
    }

    func beginThrust() {
        guard phase == .playing else { return }
        let wasThrusting = isThrusting
        isThrusting = true
        playerVY = -liftSpeed
        flashOpacity = max(flashOpacity, 0.06)
        if !wasThrusting {
            pulses.append(
                GravityFlipPulse(
                    x: playerX,
                    y: playerY,
                    radius: playerRadius,
                    life: 1
                )
            )
            SoundManager.shared.playScoreBlip()
            GameHaptics.light()
        }
    }

    func endThrust() {
        isThrusting = false
    }

    func update(delta: TimeInterval) {
        guard phase == .playing, canvasSize.width > 0, canvasSize.height > 0 else {
            decayEffects(delta: delta)
            return
        }

        gameTime += delta
        scrollSpeed = min(420, 220 + CGFloat(gameTime) * 9)

        if isThrusting {
            playerVY = -liftSpeed
        } else {
            playerVY += gravity * CGFloat(delta)
            playerVY = min(playerVY, 620)
        }

        playerY += playerVY * CGFloat(delta)

        let inset = playerRadius + 6
        if playerY - inset <= 0 || playerY + inset >= canvasSize.height {
            fail()
            return
        }

        recordTrail()
        scrollBarriers(delta: delta)
        spawnBarriersIfNeeded()
        checkCollisions()
        checkScoring()

        decayEffects(delta: delta)
    }

    private func seedInitialBarriers() {
        let spacing: CGFloat = 260
        let count = Int(ceil(canvasSize.width / spacing)) + 2
        for index in 0..<count {
            let x = canvasSize.width + CGFloat(index) * spacing
            barriers.append(makeBarrier(at: x))
        }
        nextBarrierX = barriers.last?.x ?? canvasSize.width
    }

    private func makeBarrier(at x: CGFloat) -> GravityBarrier {
        let margin = playerRadius * 3.2
        let minGap = max(96, 150 - CGFloat(gameTime) * 2.2)
        let maxGap = minGap + 36
        let gapHeight = CGFloat.random(in: minGap...maxGap)
        let gapCenterY = CGFloat.random(
            in: (margin + gapHeight / 2)...(canvasSize.height - margin - gapHeight / 2)
        )
        return GravityBarrier(
            x: x,
            gapCenterY: gapCenterY,
            gapHeight: gapHeight,
            width: CGFloat.random(in: 54...72)
        )
    }

    private func scrollBarriers(delta: TimeInterval) {
        let dx = scrollSpeed * CGFloat(delta)
        for index in barriers.indices {
            barriers[index].x -= dx
        }
        barriers.removeAll { $0.x + $0.width < -40 }
    }

    private func spawnBarriersIfNeeded() {
        guard let last = barriers.max(by: { $0.x < $1.x }) else { return }
        let spacing = max(210, 280 - CGFloat(gameTime) * 3.5)
        if last.x < canvasSize.width + spacing * 0.5 {
            nextBarrierX = last.x + spacing
            barriers.append(makeBarrier(at: nextBarrierX))
        }
    }

    private func checkCollisions() {
        let playerRect = CGRect(
            x: playerX - playerRadius,
            y: playerY - playerRadius,
            width: playerRadius * 2,
            height: playerRadius * 2
        )

        for barrier in barriers {
            let gapTop = barrier.gapCenterY - barrier.gapHeight / 2
            let gapBottom = barrier.gapCenterY + barrier.gapHeight / 2
            let topRect = CGRect(x: barrier.x, y: 0, width: barrier.width, height: gapTop)
            let bottomRect = CGRect(
                x: barrier.x,
                y: gapBottom,
                width: barrier.width,
                height: canvasSize.height - gapBottom
            )
            if playerRect.intersects(topRect) || playerRect.intersects(bottomRect) {
                fail()
                return
            }
        }
    }

    private func checkScoring() {
        for index in barriers.indices where !barriers[index].scored {
            if barriers[index].x + barriers[index].width < playerX - playerRadius {
                barriers[index].scored = true
                score += 1
                if score % 5 == 0 {
                    SoundManager.shared.playComboMilestone(level: min(1 + score / 5, 6))
                    flashOpacity = max(flashOpacity, 0.14)
                    GameHaptics.success()
                } else {
                    SoundManager.shared.playNearMiss(combo: 1)
                }
            }
        }
    }

    private func recordTrail() {
        trail.append(CGPoint(x: playerX, y: playerY))
        if trail.count > 18 {
            trail.removeFirst(trail.count - 18)
        }
    }

    private func fail() {
        phase = .gameOver
        gameOverID += 1
        flashOpacity = 0.5
        shakeIntensity = 18
        spawnDeathBurst()
        achievedNewBest = score > bestScore
        if achievedNewBest {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "gravityFlipBestScore")
            SoundManager.shared.playNewBest()
        }
        SoundManager.shared.playDeath()
        GameHaptics.error()
        SoundManager.shared.playGameOver()
    }

    private func spawnDeathBurst() {
        for _ in 0..<28 {
            let angle = CGFloat.random(in: 0...(2 * .pi))
            let speed = CGFloat.random(in: 80...260)
            particles.append(
                GravityParticle(
                    x: playerX,
                    y: playerY,
                    vx: cos(angle) * speed,
                    vy: sin(angle) * speed,
                    life: 1,
                    size: CGFloat.random(in: 3...8),
                    hue: Double.random(in: 0.45...0.85)
                )
            )
        }
    }

    private func decayEffects(delta: TimeInterval) {
        for index in particles.indices {
            particles[index].x += particles[index].vx * CGFloat(delta)
            particles[index].y += particles[index].vy * CGFloat(delta)
            particles[index].vy += 120 * CGFloat(delta)
            particles[index].life -= CGFloat(delta) * 1.8
        }
        particles.removeAll { $0.life <= 0 }
        if particles.count > 100 { particles.removeFirst(particles.count - 100) }

        for index in pulses.indices {
            pulses[index].radius += 90 * CGFloat(delta)
            pulses[index].life -= CGFloat(delta) * 2.4
        }
        pulses.removeAll { $0.life <= 0 }

        flashOpacity = max(0, flashOpacity - delta * 2.4)
        shakeIntensity = max(0, shakeIntensity - CGFloat(delta) * 48)
    }
}
