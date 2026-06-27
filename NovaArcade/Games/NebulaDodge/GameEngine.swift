import SwiftUI

@Observable
@MainActor
final class GameEngine {
    var phase: GamePhase = .menu
    var playerX: CGFloat = 0.5
    var previousPlayerX: CGFloat = 0.5
    var enemies: [Enemy] = []
    var particles: [Particle] = []
    var shockwaves: [Shockwave] = []
    var floatingTexts: [FloatingText] = []

    var score = 0
    var combo = 0
    var bestScore = UserDefaults.standard.integer(forKey: "nebulaBestScore")
    var gameTime: TimeInterval = 0
    var shakeIntensity: CGFloat = 0
    var flashOpacity: Double = 0
    var playerPulse: CGFloat = 1
    var canvasSize: CGSize = .zero
    var achievedNewBest = false
    var gameOverID = 0

    private var lastUpdate: Date?
    private var spawnAccumulator: TimeInterval = 0
    private var scoredEnemyIDs: Set<UUID> = []
    private var nearMissedEnemyIDs: Set<UUID> = []

    let playerRadius: CGFloat = 20
    let playerYInset: CGFloat = 96

    func startGame(size: CGSize) {
        canvasSize = size
        enemies.removeAll()
        particles.removeAll()
        shockwaves.removeAll()
        floatingTexts.removeAll()
        scoredEnemyIDs.removeAll()
        nearMissedEnemyIDs.removeAll()

        score = 0
        combo = 0
        gameTime = 0
        shakeIntensity = 0
        flashOpacity = 0
        achievedNewBest = false
        playerX = 0.5
        previousPlayerX = 0.5
        spawnAccumulator = 0
        lastUpdate = nil
        phase = .playing

        burstParticles(
            at: CGPoint(x: 0.5, y: 0.88),
            count: 48,
            speed: 0.35,
            hue: 0.55,
            size: 6,
            glow: true,
            normalized: true,
            canvasSize: size
        )
        GameHaptics.medium()
        SoundManager.shared.stopAmbient()
        SoundManager.shared.playStart()
    }

    func returnToMenu() {
        phase = .menu
        enemies.removeAll()
        particles.removeAll()
        shockwaves.removeAll()
        floatingTexts.removeAll()
        SoundManager.shared.playMenuReturn()
        SoundManager.shared.startAmbient()
    }

    func update(date: Date, size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }

        canvasSize = size

        let delta: TimeInterval
        if let lastUpdate {
            delta = min(date.timeIntervalSince(lastUpdate), 1 / 30)
        } else {
            delta = 1 / 60
        }
        lastUpdate = date

        // Always tick visuals so flash/shake/particles fade after death
        decayEffects(delta: delta)
        updateParticles(delta: delta, size: size)
        updateShockwaves(delta: delta)
        updateFloatingTexts(delta: delta, size: size)

        guard phase == .playing else { return }

        gameTime += delta
        moveEnemies(delta: delta, size: size)
        spawnEnemies(delta: delta, size: size)
        checkCollisions(size: size)
        checkNearMisses(size: size)
        emitPlayerTrail(size: size, delta: delta)
        playerPulse = 1 + sin(gameTime * 6) * 0.04
    }

    func setPlayerPosition(normalizedX: CGFloat, size: CGSize) {
        previousPlayerX = playerX
        playerX = min(max(normalizedX, 0.08), 0.92)

        if abs(playerX - previousPlayerX) > 0.002 {
            let px = playerX * size.width
            let py = size.height - playerYInset
            emitTrail(at: CGPoint(x: px, y: py), hue: 0.58)
        }
    }

    // MARK: - Spawning

    private func spawnEnemies(delta: TimeInterval, size: CGSize) {
        let interval = max(0.28, 1.1 - gameTime * 0.04)
        spawnAccumulator += delta

        while spawnAccumulator >= interval {
            spawnAccumulator -= interval
            let kind = Enemy.Kind.allCases.randomElement() ?? .shard
            let margin: CGFloat = 40
            let x = CGFloat.random(in: margin...(size.width - margin))

            enemies.append(
                Enemy(
                    x: x,
                    y: -40,
                    rotation: Double.random(in: 0...360),
                    spin: Double.random(in: -220...220),
                    speed: CGFloat.random(in: 140...200) + CGFloat(gameTime) * 8,
                    hue: Double.random(in: 0...1),
                    scale: kind == .pulsar ? 1.25 : 1,
                    kind: kind
                )
            )
        }
    }

    // MARK: - Movement

    private func moveEnemies(delta: TimeInterval, size: CGSize) {
        for index in enemies.indices {
            enemies[index].y += enemies[index].speed * delta
            enemies[index].rotation += enemies[index].spin * delta
        }

        for enemy in enemies where enemy.y > size.height + 60 {
            if !scoredEnemyIDs.contains(enemy.id) {
                scoredEnemyIDs.insert(enemy.id)
                score += 1 + combo / 5
                combo += 1
                SoundManager.shared.playScoreBlip()
                addFloatingText("+\(1 + combo / 5)", at: CGPoint(x: enemy.x, y: size.height - 120), hue: enemy.hue)
                if combo % 5 == 0 {
                    GameHaptics.light()
                    SoundManager.shared.playComboMilestone(level: combo / 5)
                    shockwaves.append(Shockwave(x: enemy.x, y: size.height - playerYInset, radius: 10, opacity: 0.8, hue: 0.55))
                }
            }
        }

        enemies.removeAll { $0.y > size.height + 80 }
    }

    // MARK: - Collisions

    private func playerPosition(in size: CGSize) -> CGPoint {
        CGPoint(x: playerX * size.width, y: size.height - playerYInset)
    }

    private func checkCollisions(size: CGSize) {
        let player = playerPosition(in: size)

        for enemy in enemies {
            let enemyRadius: CGFloat = (enemy.kind == .pulsar ? 28 : 22) * enemy.scale
            let dx = player.x - enemy.x
            let dy = player.y - enemy.y
            let dist = hypot(dx, dy)

            if dist < playerRadius + enemyRadius {
                triggerGameOver(at: player, hue: enemy.hue, size: size)
                return
            }
        }
    }

    private func checkNearMisses(size: CGSize) {
        let player = playerPosition(in: size)

        for enemy in enemies {
            guard !nearMissedEnemyIDs.contains(enemy.id) else { continue }
            let enemyRadius: CGFloat = (enemy.kind == .pulsar ? 28 : 22) * enemy.scale
            let dx = player.x - enemy.x
            let dy = player.y - enemy.y
            let dist = hypot(dx, dy)
            let threshold = (playerRadius + enemyRadius) * 1.45

            if dist < threshold && dist > playerRadius + enemyRadius && enemy.y > player.y - 40 {
                nearMissedEnemyIDs.insert(enemy.id)
                combo += 1
                score += 2
                shakeIntensity = max(shakeIntensity, 6)
                addFloatingText("CLOSE!", at: CGPoint(x: enemy.x, y: enemy.y), hue: 0.12)
                burstParticles(
                    at: CGPoint(x: enemy.x / size.width, y: enemy.y / size.height),
                    count: 16,
                    speed: 0.2,
                    hue: enemy.hue,
                    size: 4,
                    glow: true,
                    normalized: true,
                    canvasSize: size
                )
                GameHaptics.light()
                SoundManager.shared.playNearMiss(combo: combo)
            }
        }
    }

    private func triggerGameOver(at point: CGPoint, hue: Double, size: CGSize) {
        phase = .gameOver
        gameOverID += 1
        shakeIntensity = 24
        flashOpacity = 0.7
        combo = 0
        enemies.removeAll()

        burstParticles(
            at: CGPoint(x: point.x / size.width, y: point.y / size.height),
            count: 90,
            speed: 0.55,
            hue: hue,
            size: 8,
            glow: true,
            normalized: true,
            canvasSize: size
        )
        shockwaves.append(Shockwave(x: point.x, y: point.y, radius: 20, opacity: 1, hue: hue))
        shockwaves.append(Shockwave(x: point.x, y: point.y, radius: 12, opacity: 0.7, hue: 0.58))

        achievedNewBest = score > bestScore
        if achievedNewBest {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "nebulaBestScore")
        }

        GameHaptics.error()
        SoundManager.shared.playDeath()
        SoundManager.shared.playGameOver()
        if achievedNewBest {
            SoundManager.shared.playNewBest()
        }
    }

    // MARK: - Particles

    private func emitPlayerTrail(size: CGSize, delta: TimeInterval) {
        guard abs(playerX - previousPlayerX) > 0.0005 else { return }
        let px = playerX * size.width
        let py = size.height - playerYInset
        let intensity = min(abs(playerX - previousPlayerX) / delta, 1.5)
        let count = Int(2 + intensity * 4)
        for _ in 0..<count {
            emitTrail(at: CGPoint(x: px, y: py), hue: 0.55 + Double.random(in: -0.05...0.05))
        }
    }

    private func emitTrail(at point: CGPoint, hue: Double) {
        particles.append(
            Particle(
                x: point.x + CGFloat.random(in: -6...6),
                y: point.y + CGFloat.random(in: -6...6),
                vx: CGFloat.random(in: -20...20),
                vy: CGFloat.random(in: 10...40),
                life: 1,
                maxLife: 1,
                size: CGFloat.random(in: 3...7),
                hue: hue,
                glow: true
            )
        )
    }

    func burstParticles(
        at point: CGPoint,
        count: Int,
        speed: CGFloat,
        hue: Double,
        size: CGFloat,
        glow: Bool,
        normalized: Bool,
        canvasSize: CGSize
    ) {
        let originX = normalized ? point.x * canvasSize.width : point.x
        let originY = normalized ? point.y * canvasSize.height : point.y

        for i in 0..<count {
            let angle = (Double(i) / Double(count)) * .pi * 2 + Double.random(in: -0.2...0.2)
            let velocity = speed * CGFloat.random(in: 80...220)

            particles.append(
                Particle(
                    x: originX + CGFloat.random(in: -4...4),
                    y: originY + CGFloat.random(in: -4...4),
                    vx: cos(angle) * velocity,
                    vy: sin(angle) * velocity,
                    life: 1,
                    maxLife: CGFloat.random(in: 0.5...1.2),
                    size: size * CGFloat.random(in: 0.6...1.4),
                    hue: hue + Double.random(in: -0.08...0.08),
                    glow: glow
                )
            )
        }
    }

    private func updateParticles(delta: TimeInterval, size: CGSize) {
        for index in particles.indices {
            particles[index].x += particles[index].vx * delta
            particles[index].y += particles[index].vy * delta
            particles[index].vy += 120 * delta
            particles[index].vx *= 0.98
            particles[index].life -= delta / particles[index].maxLife
        }
        particles.removeAll { $0.life <= 0 || $0.y > size.height + 100 }
        if particles.count > 500 {
            particles.removeFirst(particles.count - 500)
        }
    }

    private func updateShockwaves(delta: TimeInterval) {
        for index in shockwaves.indices {
            shockwaves[index].radius += 280 * delta
            shockwaves[index].opacity -= delta * 1.8
        }
        shockwaves.removeAll { $0.opacity <= 0 }
    }

    private func updateFloatingTexts(delta: TimeInterval, size: CGSize) {
        for index in floatingTexts.indices {
            floatingTexts[index].y -= 40 * delta
            floatingTexts[index].life -= delta
        }
        floatingTexts.removeAll { $0.life <= 0 }
    }

    private func addFloatingText(_ text: String, at point: CGPoint, hue: Double) {
        floatingTexts.append(
            FloatingText(x: point.x, y: point.y, text: text, life: 1.2, hue: hue)
        )
    }

    private func decayEffects(delta: TimeInterval) {
        shakeIntensity = max(0, shakeIntensity - delta * 60)
        flashOpacity = max(0, flashOpacity - delta * 2.5)
    }
}
