import AVFoundation

/// Stone, crack and horn, all made from numbers, so there are no audio files.
final class Sound {
    static let shared = Sound()
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)!

    private init() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient)
        engine.attach(player)
        engine.connect(player, to: engine.mainMixerNode, format: format)
    }

    /// Higher courses ring a little higher.
    func set(row: Int) {
        let pitch = 170 + Double(row) * 28
        play(seconds: 0.22) { t in
            let knock = sin(2 * Double.pi * pitch * t) * exp(-t * 26)
            let grit = Double.random(in: -1...1) * exp(-t * 70)
            return knock * 0.5 + grit * 0.3
        }
    }

    func wood() {
        play(seconds: 0.14) { t in sin(2 * Double.pi * 420 * t) * exp(-t * 45) * 0.35 }
    }

    func crack() {
        play(seconds: 0.3) { t in
            let first = exp(-t * 30)
            let second = t > 0.09 ? exp(-(t - 0.09) * 40) * 0.7 : 0
            return Double.random(in: -1...1) * (first + second) * 0.35
        }
    }

    func horn() {
        play(seconds: 1.7) { t in
            let base = t < 0.45 ? 196.0 : 293.7
            let local = t < 0.45 ? t : t - 0.45
            let length = t < 0.45 ? 0.45 : 1.25
            let envelope = min(local * 14, 1) * max(0, 1 - local / length)
            let turn = 2 * Double.pi * base * t
            let tone = sin(turn) + sin(turn * 2) * 0.5 + sin(turn * 3) * 0.3
            return tone * envelope * 0.16
        }
    }

    private func play(seconds: Double, wave: (Double) -> Double) {
        guard Store.shared.sound else { return }
        if !engine.isRunning {
            do { try engine.start() } catch { return }
        }
        let count = Int(seconds * format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(count)),
              let samples = buffer.floatChannelData?[0] else { return }
        buffer.frameLength = AVAudioFrameCount(count)
        for i in 0..<count { samples[i] = Float(wave(Double(i) / format.sampleRate)) }
        player.scheduleBuffer(buffer, at: nil, options: .interrupts, completionHandler: nil)
        player.play()
    }
}
