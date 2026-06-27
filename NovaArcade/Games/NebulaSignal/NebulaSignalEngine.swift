import SwiftUI

@Observable
@MainActor
final class NebulaSignalEngine {
    var phase: NebulaSignalPhase = .menu
    var sequence: [Int] = []
    var playerProgress = 0
    var highlightedOrb: Int?
    var score = 0
    var bestScore = UserDefaults.standard.integer(forKey: "nebulaSignalBestScore")
    var achievedNewBest = false
    var gameOverID = 0
    var particles: [SignalParticle] = []
    var flashOpacity: Double = 0
    var shakeIntensity: CGFloat = 0
    var statusMessage = ""

    private var playbackTask: Task<Void, Never>?

    func startGame() {
        playbackTask?.cancel()
        sequence = []
        playerProgress = 0
        highlightedOrb = nil
        score = 0
        achievedNewBest = false
        particles.removeAll()
        flashOpacity = 0
        shakeIntensity = 0
        statusMessage = "Watch the sequence..."
        phase = .showingSequence
        SoundManager.shared.playStart()
        GameHaptics.medium()
        beginNextRound()
    }

    func returnToMenu() {
        playbackTask?.cancel()
        phase = .menu
        highlightedOrb = nil
        playbackTask = nil
    }

    func tapOrb(_ index: Int) {
        guard phase == .playerInput,
              sequence.indices.contains(playerProgress),
              (0..<4).contains(index) else { return }

        pulseOrb(index, burst: 10)
        playOrbTone(index)

        if sequence[playerProgress] != index {
            failGame()
            return
        }

        playerProgress += 1
        GameHaptics.light()

        if playerProgress >= sequence.count {
            completeRound()
        }
    }

    private func beginNextRound() {
        sequence.append(Int.random(in: 0..<4))
        playerProgress = 0
        phase = .showingSequence
        statusMessage = "Watch the sequence..."

        playbackTask = Task {
            try? await Task.sleep(for: .milliseconds(550))
            guard !Task.isCancelled, phase != .menu, phase != .gameOver else { return }

            let stepDelay = max(0.32, 0.58 - Double(sequence.count) * 0.015)
            for orb in sequence {
                guard !Task.isCancelled else { return }
                highlightedOrb = orb
                pulseOrb(orb, burst: 14)
                playOrbTone(orb)
                try? await Task.sleep(for: .milliseconds(Int(stepDelay * 1000)))
                highlightedOrb = nil
                try? await Task.sleep(for: .milliseconds(110))
            }

            guard !Task.isCancelled else { return }
            phase = .playerInput
            statusMessage = "Your turn — repeat it!"
        }
    }

    private func completeRound() {
        score = sequence.count
        statusMessage = "Perfect! Next sequence..."
        flashOpacity = 0.18
        SoundManager.shared.playComboMilestone(level: min(1 + score / 3, 6))
        GameHaptics.success()

        playbackTask = Task {
            try? await Task.sleep(for: .milliseconds(700))
            guard phase != .menu, phase != .gameOver else { return }
            beginNextRound()
        }
    }

    private func failGame() {
        playbackTask?.cancel()
        phase = .gameOver
        gameOverID += 1
        highlightedOrb = nil
        flashOpacity = 0.45
        shakeIntensity = 16
        statusMessage = "Wrong orb!"
        achievedNewBest = score > bestScore
        if achievedNewBest {
            bestScore = score
            UserDefaults.standard.set(bestScore, forKey: "nebulaSignalBestScore")
            SoundManager.shared.playNewBest()
        }
        SoundManager.shared.playDeath()
        GameHaptics.error()
        SoundManager.shared.playGameOver()
    }

    func update(delta: TimeInterval) {
        for index in particles.indices {
            particles[index].x += particles[index].vx * delta
            particles[index].y += particles[index].vy * delta
            particles[index].life -= delta * 1.6
        }
        particles.removeAll { $0.life <= 0 }
        if particles.count > 120 { particles.removeFirst(particles.count - 120) }

        flashOpacity = max(0, flashOpacity - delta * 2.2)
        shakeIntensity = max(0, shakeIntensity - delta * 50)
    }

    private func pulseOrb(_ index: Int, burst: Int) {
        let angleOffset = Double(index) * (.pi / 2)
        for i in 0..<burst {
            let angle = angleOffset + (Double(i) / Double(burst)) * .pi * 2
            let speed = CGFloat.random(in: 60...180)
            particles.append(
                SignalParticle(
                    orbIndex: index,
                    x: 0,
                    y: 0,
                    vx: cos(angle) * speed,
                    vy: sin(angle) * speed,
                    life: 1,
                    size: CGFloat.random(in: 3...7),
                    hue: SignalOrbStyle.all[index].hue
                )
            )
        }
    }

    private func playOrbTone(_ index: Int) {
        SoundManager.shared.playNearMiss(combo: index + 1)
    }
}
