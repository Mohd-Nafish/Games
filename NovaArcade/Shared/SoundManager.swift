import AVFoundation

@Observable
@MainActor
final class SoundManager {
    static let shared = SoundManager()

    var isEnabled: Bool {
        didSet {
            UserDefaults.standard.set(isEnabled, forKey: "nebulaSoundEnabled")
            if !isEnabled {
                stopAmbient()
                stopGunfire()
            }
        }
    }

    private let engine = AVAudioEngine()
    private let sfxNode = AVAudioPlayerNode()
    private let ambientNode = AVAudioPlayerNode()
    private let gunfireNode = AVAudioPlayerNode()
    private let playbackFormat = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 2)!

    private var isEngineRunning = false
    private var ambientPlaying = false
    private var gunfirePlaying = false
    private var gunfireBuffer: AVAudioPCMBuffer?
    private var nextGunfireTime: AVAudioTime?
    private var sfxGeneration = 0

    private var lastNearMissTime: TimeInterval = 0
    private var lastScoreBlipTime: TimeInterval = 0

    private var sampleRate: Double { playbackFormat.sampleRate }

    private init() {
        if UserDefaults.standard.object(forKey: "nebulaSoundEnabled") == nil {
            UserDefaults.standard.set(true, forKey: "nebulaSoundEnabled")
        }
        isEnabled = UserDefaults.standard.bool(forKey: "nebulaSoundEnabled")
        setupEngine()
    }

    // MARK: - Public SFX

    func playStart() {
        playSweep(from: 280, to: 720, duration: 0.28, volume: 0.35)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { [weak self] in
            self?.playTone(frequency: 520, duration: 0.18, volume: 0.2)
        }
    }

    func playNearMiss(combo: Int) {
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastNearMissTime > 0.18 else { return }
        lastNearMissTime = now

        let pitch = 880 + Double(min(combo, 12)) * 40
        playTone(frequency: pitch, duration: 0.1, volume: 0.28, attack: 0.002, decay: 14)
        playTone(frequency: pitch * 1.5, duration: 0.06, volume: 0.12, attack: 0.001, decay: 20)
    }

    func playComboMilestone(level: Int) {
        let base = 440 + Double(level % 6) * 55
        playArpeggio(frequencies: [base, base * 1.25, base * 1.5], noteDuration: 0.07, volume: 0.25)
    }

    func playScoreBlip() {
        let now = Date().timeIntervalSinceReferenceDate
        guard now - lastScoreBlipTime > 0.12 else { return }
        lastScoreBlipTime = now
        playTone(frequency: 640, duration: 0.05, volume: 0.1, attack: 0.001, decay: 25)
    }

    func playDeath() {
        playNoiseBurst(duration: 0.35, volume: 0.4)
        playTone(frequency: 72, duration: 0.5, volume: 0.55, attack: 0.001, decay: 4)
        playTone(frequency: 48, duration: 0.65, volume: 0.35, attack: 0.002, decay: 3)
    }

    func playGameOver() {
        let generation = sfxGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
            guard let self, generation == self.sfxGeneration else { return }
            self.playSweep(from: 180, to: 60, duration: 0.7, volume: 0.22)
        }
    }

    func playNewBest() {
        let generation = sfxGeneration
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) { [weak self] in
            guard let self, generation == self.sfxGeneration else { return }
            self.playArpeggio(
                frequencies: [523, 659, 784, 1047],
                noteDuration: 0.12,
                volume: 0.3
            )
        }
    }

    func playMenuReturn() {
        playSweep(from: 400, to: 200, duration: 0.35, volume: 0.2)
    }

    func playRetry() {
        playSweep(from: 200, to: 600, duration: 0.22, volume: 0.28)
    }

    func startGunfire() {
        guard isEnabled, !gunfirePlaying else { return }
        ensureEngineRunning()

        if gunfireBuffer == nil {
            gunfireBuffer = loadGunfireBuffer()
        }
        guard gunfireBuffer != nil else { return }

        gunfirePlaying = true
        nextGunfireTime = nil

        if !gunfireNode.isPlaying {
            gunfireNode.play()
        }

        for _ in 0..<4 {
            queueGunfireBuffer()
        }
    }

    func stopGunfire() {
        gunfirePlaying = false
        nextGunfireTime = nil
        gunfireNode.stop()
        gunfireNode.reset()
    }

    func stopGameplayAudio() {
        sfxGeneration += 1
        stopGunfire()
        sfxNode.stop()
        sfxNode.reset()
    }

    private func queueGunfireBuffer() {
        guard gunfirePlaying, let gunfireBuffer else { return }

        let sampleRate = gunfireNode.outputFormat(forBus: 0).sampleRate
        let frameLength = Int64(gunfireBuffer.frameLength)

        if nextGunfireTime == nil {
            if let nodeTime = gunfireNode.lastRenderTime,
               let playerTime = gunfireNode.playerTime(forNodeTime: nodeTime) {
                nextGunfireTime = AVAudioTime(sampleTime: playerTime.sampleTime, atRate: sampleRate)
            } else {
                nextGunfireTime = AVAudioTime(sampleTime: 0, atRate: sampleRate)
            }
        }

        let scheduleTime = nextGunfireTime
        nextGunfireTime = AVAudioTime(
            sampleTime: scheduleTime!.sampleTime + frameLength,
            atRate: sampleRate
        )

        gunfireNode.scheduleBuffer(gunfireBuffer, at: scheduleTime, options: []) { [weak self] in
            Task { @MainActor in
                guard let self, self.gunfirePlaying else { return }
                self.queueGunfireBuffer()
            }
        }
    }

    // MARK: - Ambient

    func startAmbient() {
        guard isEnabled, !ambientPlaying else { return }
        ensureEngineRunning()

        let duration = 4.0
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = makeBuffer(frameCount: frameCount) else { return }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let lfo = sin(time * 0.4) * 0.15 + 0.85
            let wave =
                sin(2 * .pi * 55 * time) * 0.5 +
                sin(2 * .pi * 82.5 * time) * 0.25 +
                sin(2 * .pi * 110 * time) * 0.1
            writeSample(Float(wave * lfo * 0.12), to: buffer, frame: frame)
        }

        ambientNode.scheduleBuffer(buffer, at: nil, options: .loops, completionHandler: nil)
        if !ambientNode.isPlaying {
            ambientNode.play()
        }
        ambientPlaying = true
    }

    func stopAmbient() {
        ambientNode.stop()
        ambientPlaying = false
    }

    // MARK: - Engine

    private func setupEngine() {
        engine.attach(sfxNode)
        engine.attach(ambientNode)
        engine.attach(gunfireNode)
        let mixer = engine.mainMixerNode
        engine.connect(sfxNode, to: mixer, format: playbackFormat)
        engine.connect(ambientNode, to: mixer, format: playbackFormat)
        engine.connect(gunfireNode, to: mixer, format: playbackFormat)
        ambientNode.volume = 0.9
        sfxNode.volume = 1
        gunfireNode.volume = 0.95
    }

    private func ensureEngineRunning() {
        guard isEnabled, !isEngineRunning else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
            try engine.start()
            isEngineRunning = true
        } catch {
            isEngineRunning = false
        }
    }

    private func makeBuffer(frameCount: AVAudioFrameCount) -> AVAudioPCMBuffer? {
        guard let buffer = AVAudioPCMBuffer(pcmFormat: playbackFormat, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        return buffer
    }

    private func writeSample(_ sample: Float, to buffer: AVAudioPCMBuffer, frame: Int) {
        guard let channels = buffer.floatChannelData else { return }
        let channelCount = Int(buffer.format.channelCount)
        for channel in 0..<channelCount {
            channels[channel][frame] = sample
        }
    }

    private func playTone(
        frequency: Double,
        duration: Double,
        volume: Float,
        attack: Double = 0.005,
        decay: Double = 8
    ) {
        guard isEnabled else { return }
        ensureEngineRunning()

        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = makeBuffer(frameCount: frameCount) else { return }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let attackEnv = min(time / attack, 1)
            let decayEnv = exp(-time * decay)
            let envelope = attackEnv * decayEnv
            writeSample(Float(sin(2 * .pi * frequency * time) * envelope) * volume, to: buffer, frame: frame)
        }

        scheduleSFX(buffer)
    }

    private func playSweep(from startFreq: Double, to endFreq: Double, duration: Double, volume: Float) {
        guard isEnabled else { return }
        ensureEngineRunning()

        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = makeBuffer(frameCount: frameCount) else { return }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let progress = time / duration
            let frequency = startFreq + (endFreq - startFreq) * progress
            let envelope = exp(-progress * 3) * (1 - progress * 0.3)
            writeSample(Float(sin(2 * .pi * frequency * time) * envelope) * volume, to: buffer, frame: frame)
        }

        scheduleSFX(buffer)
    }

    private func playArpeggio(frequencies: [Double], noteDuration: Double, volume: Float) {
        guard isEnabled else { return }
        ensureEngineRunning()

        let totalDuration = noteDuration * Double(frequencies.count) + 0.05
        let frameCount = AVAudioFrameCount(sampleRate * totalDuration)
        guard let buffer = makeBuffer(frameCount: frameCount) else { return }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            var sample = 0.0
            for (index, frequency) in frequencies.enumerated() {
                let start = Double(index) * noteDuration
                let local = time - start
                if local >= 0, local < noteDuration {
                    let env = exp(-local * 10) * (1 - local / noteDuration)
                    sample += sin(2 * .pi * frequency * local) * env
                }
            }
            writeSample(Float(sample) * volume, to: buffer, frame: frame)
        }

        scheduleSFX(buffer)
    }

    private func playNoiseBurst(duration: Double, volume: Float) {
        guard isEnabled else { return }
        ensureEngineRunning()

        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = makeBuffer(frameCount: frameCount) else { return }

        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let envelope = exp(-time * 7)
            let noise = Double.random(in: -1...1)
            writeSample(Float(noise * envelope) * volume, to: buffer, frame: frame)
        }

        scheduleSFX(buffer)
    }

    private func scheduleSFX(_ buffer: AVAudioPCMBuffer) {
        sfxNode.scheduleBuffer(buffer, completionHandler: nil)
        if !sfxNode.isPlaying {
            sfxNode.play()
        }
    }

    private func loadGunfireBuffer() -> AVAudioPCMBuffer? {
        guard let url = Bundle.main.url(forResource: "machine-gun-burst", withExtension: "m4a") else {
            return nil
        }

        do {
            let file = try AVAudioFile(forReading: url)
            guard let sourceBuffer = AVAudioPCMBuffer(
                pcmFormat: file.processingFormat,
                frameCapacity: AVAudioFrameCount(file.length)
            ) else {
                return nil
            }

            try file.read(into: sourceBuffer)
            let converted = convertBuffer(sourceBuffer, to: playbackFormat)
            return converted.flatMap { trimSilence(from: $0) }
        } catch {
            return nil
        }
    }

    private func trimSilence(from buffer: AVAudioPCMBuffer, threshold: Float = 0.03) -> AVAudioPCMBuffer? {
        guard let channelData = buffer.floatChannelData else { return buffer }

        let frameLength = Int(buffer.frameLength)
        let channelCount = Int(buffer.format.channelCount)
        guard frameLength > 0 else { return buffer }

        func amplitude(at frame: Int) -> Float {
            var peak: Float = 0
            for channel in 0..<channelCount {
                peak = max(peak, abs(channelData[channel][frame]))
            }
            return peak
        }

        var start = 0
        var end = frameLength - 1

        while start < frameLength && amplitude(at: start) < threshold { start += 1 }
        while end > start && amplitude(at: end) < threshold { end -= 1 }

        let trimmedLength = end - start + 1
        guard trimmedLength > 0 else { return buffer }

        if trimmedLength == frameLength {
            return buffer
        }

        guard let trimmed = AVAudioPCMBuffer(
            pcmFormat: buffer.format,
            frameCapacity: AVAudioFrameCount(trimmedLength)
        ) else {
            return buffer
        }

        trimmed.frameLength = AVAudioFrameCount(trimmedLength)
        for channel in 0..<channelCount {
            for frame in 0..<trimmedLength {
                trimmed.floatChannelData![channel][frame] = channelData[channel][start + frame]
            }
        }

        return trimmed
    }

    private func convertBuffer(_ source: AVAudioPCMBuffer, to format: AVAudioFormat) -> AVAudioPCMBuffer? {
        if source.format == format {
            return source
        }

        guard let converter = AVAudioConverter(from: source.format, to: format) else {
            return nil
        }

        let ratio = format.sampleRate / source.format.sampleRate
        let capacity = AVAudioFrameCount(ceil(Double(source.frameLength) * ratio))
        guard let destination = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: capacity) else {
            return nil
        }

        var supplied = false
        var error: NSError?
        let status = converter.convert(to: destination, error: &error) { _, outStatus in
            if supplied {
                outStatus.pointee = .noDataNow
                return nil
            }
            supplied = true
            outStatus.pointee = .haveData
            return source
        }

        guard status != .error else { return nil }
        return destination
    }
}
