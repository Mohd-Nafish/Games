import SwiftUI

@Observable
@MainActor
final class OrbitalShooterEngine {
    var phase: OrbitalShooterPhase = .menu
    var score = 0
    var combo = 0
    var bestScore = UserDefaults.standard.integer(forKey: "orbitalShooterBestScore")
    var lives = 3
    var wave = 1
    var achievedNewBest = false
    var gameOverID = 0

    var bullets: [ShooterBullet] = []
    var enemies: [ShooterEnemy] = []
    var particles: [ShooterParticle] = []
    var shockRings: [ShockRing] = []

    var playerX: CGFloat = 0.5
    var isFiring = false
    var flashOpacity: Double = 0
    var shakeIntensity: CGFloat = 0
    var canvasSize: CGSize = .zero
    var corePulse: CGFloat = 1

    private var spawnTimer: TimeInterval = 0
    private var fireCooldown: TimeInterval = 0
    private var shotsFired = 0
    private var gameTime: TimeInterval = 0
    private var lastUpdate: Date?

    private let fireInterval: TimeInterval = 0.095

    let playerRadius: CGFloat = 22
    let playerYInset: CGFloat = 88

    var playerPosition: CGPoint {
        CGPoint(x: playerX * canvasSize.width, y: canvasSize.height - playerYInset)
    }

    func startGame() {
        score = 0
        combo = 0
        lives = 3
        wave = 1
        bullets.removeAll()
        enemies.removeAll()
        particles.removeAll()
        shockRings.removeAll()
        flashOpacity = 0
        shakeIntensity = 0
        spawnTimer = 0
        gameTime = 0
        lastUpdate = nil
        achievedNewBest = false
        playerX = 0.5
        isFiring = false
        fireCooldown = 0
        shotsFired = 0
        SoundManager.shared.stopGunfire()
        phase = .playing
        SoundManager.shared.stopAmbient()
        SoundManager.shared.playStart()
        GameHaptics.medium()
    }

    func returnToMenu() {
        phase = .menu
        isFiring = false
        SoundManager.shared.stopGunfire()
        bullets.removeAll()
        enemies.removeAll()
        particles.removeAll()
        shockRings.removeAll()
    }

    func setPlayerPosition(normalizedX: CGFloat, size: CGSize) {
        canvasSize = size
        guard size.width > 0 else { return }
        let inset = (playerRadius + 12) / size.width
        playerX = min(max(normalizedX, inset), 1 - inset)
    }

    func beginFiring() {
        guard phase == .playing else { return }
        let wasFiring = isFiring
        isFiring = true
        if !wasFiring {
            SoundManager.shared.startGunfire()
        }
        if fireCooldown <= 0 {
            fireShot()
            fireCooldown = fireInterval
        }
    }

    func stopFiring() {
        guard isFiring else { return }
        isFiring = false
        SoundManager.shared.stopGunfire()
    }

    private func fireShot() {
        guard phase == .playing, canvasSize.width > 0 else { return }
        let speed: CGFloat = 720
        let player = playerPosition
        bullets.append(
            ShooterBullet(
                x: player.x,
                y: player.y,
                vx: 0,
                vy: -speed
            )
        )
        spawnMuzzleFlash(at: player)
        shotsFired += 1
        if shotsFired % 2 == 1 {
            GameHaptics.light()
        }
    }

    private func updateFiring(delta: TimeInterval) {
        guard isFiring, phase == .playing else { return }
        fireCooldown -= delta
        while fireCooldown <= 0 {
            fireShot()
            fireCooldown += fireInterval
        }
    }

    func update(date: Date, size: CGSize) {
        canvasSize = size
        let delta: TimeInterval
        if let lastUpdate {
            delta = min(date.timeIntervalSince(lastUpdate), 1 / 30)
        } else {
            delta = 1 / 60
        }
        lastUpdate = date

        decayEffects(delta: delta)
        updateParticles(delta: delta)
        updateShockRings(delta: delta)

        guard phase == .playing, size.width > 0, size.height > 0 else { return }

        gameTime += delta
        wave = 1 + Int(gameTime / 18)

        corePulse = 1 + sin(date.timeIntervalSinceReferenceDate * 5) * 0.04
        updateFiring(delta: delta)
        moveBullets(delta: delta, size: size)
        moveEnemies(delta: delta, size: size)
        spawnEnemies(delta: delta, size: size)
        checkBulletHits()
        checkPlayerHits()
        checkEscapedEnemies(size: size)
    }

    // MARK: - Spawning

    private var maxEnemiesOnScreen: Int {
        if gameTime < 20 { return 6 }
        if gameTime < 45 { return 8 }
        return 10
    }

    private func spawnEnemies(delta: TimeInterval, size: CGSize) {
        guard enemies.count < maxEnemiesOnScreen else { return }

        let interval = max(0.36, 0.56 - Double(wave - 1) * 0.08)
        spawnTimer += delta
        while spawnTimer >= interval, enemies.count < maxEnemiesOnScreen {
            spawnTimer -= interval
            let spawnCount: Int
            if wave >= 6, Int.random(in: 0..<100) < 30 {
                spawnCount = 2
            } else {
                spawnCount = 1
            }
            for _ in 0..<spawnCount where enemies.count < maxEnemiesOnScreen {
                spawnEnemy(size: size)
            }
        }
    }

    private func spawnEnemy(size: CGSize) {
        let radius = CGFloat.random(in: 18...26)
        let sideMargin: CGFloat = 12
        let minX = radius + sideMargin
        let maxX = size.width - radius - sideMargin
        guard maxX > minX else { return }
        let x = CGFloat.random(in: minX...maxX)
        let speed = CGFloat.random(in: 140...185) + CGFloat(wave - 1) * 8
        enemies.append(
            ShooterEnemy(
                x: x,
                y: -radius,
                vx: CGFloat.random(in: -20...20),
                vy: speed,
                radius: radius,
                hue: Double.random(in: 0...1),
                wobblePhase: Double.random(in: 0...6.28)
            )
        )
    }

    // MARK: - Movement

    private func moveBullets(delta: TimeInterval, size: CGSize) {
        for index in bullets.indices {
            bullets[index].x += bullets[index].vx * delta
            bullets[index].y += bullets[index].vy * delta
        }
        bullets.removeAll { bullet in
            bullet.x < -20 || bullet.x > size.width + 20 ||
            bullet.y < -20 || bullet.y > size.height + 20
        }
    }

    private func moveEnemies(delta: TimeInterval, size: CGSize) {
        let time = Date().timeIntervalSinceReferenceDate
        let sideMargin: CGFloat = 12

        for index in enemies.indices {
            enemies[index].x += enemies[index].vx * delta
            enemies[index].y += enemies[index].vy * delta
            enemies[index].x += sin(time * 2 + enemies[index].wobblePhase) * 28 * delta

            let radius = enemies[index].radius
            let minX = radius + sideMargin
            let maxX = size.width - radius - sideMargin

            if enemies[index].x < minX {
                enemies[index].x = minX
                enemies[index].vx = max(enemies[index].vx, 0)
            } else if enemies[index].x > maxX {
                enemies[index].x = maxX
                enemies[index].vx = min(enemies[index].vx, 0)
            }
        }
    }

    private func checkEscapedEnemies(size: CGSize) {
        let escapeLine = size.height - playerYInset + playerRadius
        let escaped = enemies.filter { $0.y - $0.radius > escapeLine }
        guard !escaped.isEmpty else { return }

        let escapedIDs = Set(escaped.map(\.id))
        enemies.removeAll { escapedIDs.contains($0.id) }

        for enemy in escaped {
            registerEscapedEnemy(enemy, triggersGameOver: false)
        }

        if lives <= 0 {
            triggerGameOver()
        }
    }

    private func registerEscapedEnemy(_ enemy: ShooterEnemy, triggersGameOver: Bool = true) {
        combo = 0
        score = max(0, score - 1)
        lives -= 1
        flashOpacity = max(flashOpacity, 0.28)
        shakeIntensity = max(shakeIntensity, 14)
        explode(at: CGPoint(x: enemy.x, y: enemy.y), hue: 0.98, count: 22)
        if lives > 0 {
            SoundManager.shared.playDeath()
        }
        GameHaptics.error()

        if triggersGameOver, lives <= 0 {
            triggerGameOver()
        }
    }

    // MARK: - Collisions

    private func checkBulletHits() {
        var bulletIDsToRemove: Set<UUID> = []
        var destroyedEnemyIDs: Set<UUID> = []

        for bullet in bullets where !bulletIDsToRemove.contains(bullet.id) {
            for enemy in enemies where !destroyedEnemyIDs.contains(enemy.id) {
                let dx = bullet.x - enemy.x
                let dy = bullet.y - enemy.y
                if hypot(dx, dy) < enemy.radius + 12 {
                    destroyedEnemyIDs.insert(enemy.id)
                    bulletIDsToRemove.insert(bullet.id)
                    destroyEnemy(enemy)
                    break
                }
            }
        }

        bullets.removeAll { bulletIDsToRemove.contains($0.id) }
        enemies.removeAll { destroyedEnemyIDs.contains($0.id) }
    }

    private func destroyEnemy(_ enemy: ShooterEnemy) {
        guard phase == .playing else { return }
        combo += 1
        score += 1 + combo / 4
        explode(at: CGPoint(x: enemy.x, y: enemy.y), hue: enemy.hue, count: 16)
        shockRings.append(ShockRing(x: enemy.x, y: enemy.y, radius: enemy.radius, opacity: 0.45, hue: enemy.hue))
        if combo % 5 == 0 {
            SoundManager.shared.playComboMilestone(level: combo / 5)
        } else {
            SoundManager.shared.playNearMiss(combo: combo)
        }
        GameHaptics.light()
    }

    private func checkPlayerHits() {
        let player = playerPosition
        for enemy in enemies {
            let dist = hypot(player.x - enemy.x, player.y - enemy.y)
            if dist < playerRadius + enemy.radius {
                enemies.removeAll { $0.id == enemy.id }
                lives -= 1
                combo = 0
                flashOpacity = 0.32
                shakeIntensity = 18
                explode(at: CGPoint(x: enemy.x, y: enemy.y), hue: 0.98, count: 35)
                if lives > 0 {
                    SoundManager.shared.playDeath()
                }
                GameHaptics.error()
                if lives <= 0 {
                    triggerGameOver()
                }
                return
            }
        }
    }

    private func triggerGameOver() {
        guard phase != .gameOver else { return }
        SoundManager.shared.stopGameplayAudio()
        isFiring = false
        phase = .gameOver
        gameOverID += 1
        achievedNewBest = score > bestScore
        if achievedNewBest {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "orbitalShooterBestScore")
            SoundManager.shared.playNewBest()
        }
        SoundManager.shared.playGameOver()
    }

    // MARK: - Effects

    private func spawnMuzzleFlash(at point: CGPoint) {
        for _ in 0..<6 {
            let angle = -.pi / 2 + Double.random(in: -0.25...0.25)
            let speed = CGFloat.random(in: 80...160)
            particles.append(
                ShooterParticle(
                    x: point.x,
                    y: point.y,
                    vx: cos(angle) * speed,
                    vy: sin(angle) * speed,
                    life: 1,
                    size: CGFloat.random(in: 2...5),
                    hue: 0.08
                )
            )
        }
    }

    private func explode(at point: CGPoint, hue: Double, count: Int) {
        for index in 0..<count {
            let angle = (Double(index) / Double(count)) * .pi * 2
            let speed = CGFloat.random(in: 100...320)
            particles.append(
                ShooterParticle(
                    x: point.x,
                    y: point.y,
                    vx: cos(angle) * speed,
                    vy: sin(angle) * speed,
                    life: 1,
                    size: CGFloat.random(in: 2...6),
                    hue: hue
                )
            )
        }
    }

    private func updateParticles(delta: TimeInterval) {
        for index in particles.indices {
            particles[index].x += particles[index].vx * delta
            particles[index].y += particles[index].vy * delta
            particles[index].vy += 60 * delta
            particles[index].life -= delta * 1.4
        }
        particles.removeAll { $0.life <= 0 }
        if particles.count > 220 { particles.removeFirst(particles.count - 220) }
    }

    private func updateShockRings(delta: TimeInterval) {
        for index in shockRings.indices {
            shockRings[index].radius += 200 * delta
            shockRings[index].opacity -= delta * 2
        }
        shockRings.removeAll { $0.opacity <= 0 }
    }

    private func decayEffects(delta: TimeInterval) {
        flashOpacity = max(0, flashOpacity - delta * 2.5)
        shakeIntensity = max(0, shakeIntensity - delta * 55)
    }
}
