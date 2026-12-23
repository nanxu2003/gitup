import AVFoundation
import Foundation
import UIKit

@MainActor
final class GameAudio {
    static let shared = GameAudio()

    var soundEnabled: Bool {
        didSet { UserDefaults.standard.set(soundEnabled, forKey: "lb.soundEnabled") }
    }
    var hapticsEnabled: Bool {
        didSet { UserDefaults.standard.set(hapticsEnabled, forKey: "lb.hapticsEnabled") }
    }

    private var engine: AVAudioEngine?
    private var players: [AVAudioPlayerNode] = []
    private var nextPlayerIndex = 0
    private var buffers: [Cue: AVAudioPCMBuffer] = [:]
    private let sampleRate: Double = 44100

    enum Cue: CaseIterable {
        case tap, coin, recruit, merge, battleStart, hit, skill, shield, heal, threat, victory, defeat
    }

    private init() {
        if UserDefaults.standard.object(forKey: "lb.soundEnabled") == nil {
            soundEnabled = true
        } else {
            soundEnabled = UserDefaults.standard.bool(forKey: "lb.soundEnabled")
        }
        if UserDefaults.standard.object(forKey: "lb.hapticsEnabled") == nil {
            hapticsEnabled = true
        } else {
            hapticsEnabled = UserDefaults.standard.bool(forKey: "lb.hapticsEnabled")
        }
    }

    func play(_ cue: Cue) {
        if hapticsEnabled {
            triggerHaptic(for: cue)
        }
        guard soundEnabled else { return }
        let env = ProcessInfo.processInfo.environment
        guard env["XCTestConfigurationFilePath"] == nil && env["LITTLE_BANNERS_TEST_SAVE"] == nil else { return }
        ensureEngine()
        guard let engine, let buffer = buffers[cue], !players.isEmpty else { return }
        if !engine.isRunning {
            try? engine.start()
        }
        let node = players[nextPlayerIndex % players.count]
        nextPlayerIndex += 1
        node.stop()
        node.scheduleBuffer(buffer, at: nil, options: [], completionHandler: nil)
        node.play()
    }

    private func triggerHaptic(for cue: Cue) {
        switch cue {
        case .tap:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .coin, .recruit, .heal, .shield:
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        case .hit:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred(intensity: 0.7)
        case .skill, .battleStart, .threat:
            UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
        case .merge, .victory:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .defeat:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
    }

    private func ensureEngine() {
        guard engine == nil else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            return
        }
        let eng = AVAudioEngine()
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else { return }
        var createdPlayers: [AVAudioPlayerNode] = []
        for _ in 0..<4 {
            let player = AVAudioPlayerNode()
            eng.attach(player)
            eng.connect(player, to: eng.mainMixerNode, format: format)
            createdPlayers.append(player)
        }
        eng.mainMixerNode.outputVolume = 0.42
        do {
            try eng.start()
            self.engine = eng
            self.players = createdPlayers
            for cue in Cue.allCases {
                buffers[cue] = synthesize(cue, format: format)
            }
        } catch {
            self.engine = nil
        }
    }

    private func synthesize(_ cue: Cue, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        // Pentatonic scale (C5, D5, E5, G5, A5, C6) for warm Chinese folk/adventure feel
        switch cue {
        case .tap:
            return render(duration: 0.07, format: format) { t in
                let env = exp(-t * 58.0)
                let wood = sin(2 * .pi * 520 * t) * 0.5 + sin(2 * .pi * 980 * t) * 0.25
                return Float(wood * env * 0.35)
            }
        case .coin:
            return renderNotes([(880, 0.0, 0.14), (1318.5, 0.06, 0.20)], volume: 0.28, format: format)
        case .recruit:
            return renderNotes([(523.25, 0.0, 0.16), (659.25, 0.07, 0.18), (783.99, 0.14, 0.24)], volume: 0.28, format: format)
        case .merge:
            return renderNotes([(523.25, 0.0, 0.16), (659.25, 0.07, 0.18), (783.99, 0.14, 0.22), (1046.5, 0.22, 0.36)], volume: 0.32, format: format)
        case .battleStart:
            return render(duration: 0.55, format: format) { t in
                let drumEnv = exp(-t * 8.5)
                let freq = 135.0 * exp(-t * 4.0) + 62.0
                let drum = sin(2 * .pi * freq * t) * drumEnv
                let gongEnv = exp(-t * 3.8)
                let gong = (sin(2 * .pi * 392 * t) * 0.4 + sin(2 * .pi * 587.33 * t) * 0.25 + sin(2 * .pi * 784 * t) * 0.15) * gongEnv
                return Float((drum * 0.55 + gong * 0.35) * 0.48)
            }
        case .hit:
            return render(duration: 0.11, format: format) { t in
                let env = exp(-t * 34.0)
                let thump = sin(2 * .pi * (190 - 90 * min(1, t * 10)) * t)
                let snap = sin(2 * .pi * 1240 * t) * exp(-t * 65.0)
                return Float((thump * 0.65 + snap * 0.35) * env * 0.36)
            }
        case .skill:
            return renderNotes([(587.33, 0.0, 0.18), (783.99, 0.06, 0.20), (1174.66, 0.12, 0.30)], volume: 0.32, format: format)
        case .shield:
            return renderNotes([(440.0, 0.0, 0.18), (659.25, 0.05, 0.22)], volume: 0.26, format: format)
        case .heal:
            return renderNotes([(659.25, 0.0, 0.16), (880.0, 0.08, 0.22), (1046.5, 0.15, 0.24)], volume: 0.24, format: format)
        case .threat:
            return render(duration: 0.40, format: format) { t in
                let env = exp(-t * 6.5)
                let horn = sin(2 * .pi * 220 * t) * 0.5 + sin(2 * .pi * 330 * t) * 0.3 + sin(2 * .pi * 146.8 * t) * 0.4
                return Float(horn * env * 0.35)
            }
        case .victory:
            return renderNotes([
                (523.25, 0.00, 0.18),
                (659.25, 0.11, 0.18),
                (783.99, 0.22, 0.20),
                (1046.5, 0.34, 0.48)
            ], volume: 0.34, format: format)
        case .defeat:
            return renderNotes([
                (440.0, 0.00, 0.24),
                (392.0, 0.18, 0.24),
                (329.63, 0.36, 0.45)
            ], volume: 0.28, format: format)
        }
    }

    private func render(duration: Double, format: AVAudioFormat, sample: (Double) -> Float) -> AVAudioPCMBuffer? {
        let count = AVAudioFrameCount(duration * sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: count),
              let channel = buffer.floatChannelData?[0] else { return nil }
        buffer.frameLength = count
        for i in 0..<Int(count) {
            let t = Double(i) / sampleRate
            channel[i] = max(-0.95, min(0.95, sample(t)))
        }
        return buffer
    }

    private func renderNotes(_ notes: [(freq: Double, start: Double, dur: Double)], volume: Double, format: AVAudioFormat) -> AVAudioPCMBuffer? {
        let total = notes.map { $0.start + $0.dur }.max() ?? 0.3
        return render(duration: total, format: format) { t in
            var mix = 0.0
            for note in notes {
                guard t >= note.start, t <= note.start + note.dur else { continue }
                let local = t - note.start
                let attack = min(1.0, local / 0.008)
                let decay = exp(-local * (6.5 / max(0.12, note.dur)))
                let wave = sin(2 * .pi * note.freq * local) * 0.72
                    + sin(2 * .pi * note.freq * 2.0 * local) * 0.20
                    + sin(2 * .pi * note.freq * 3.0 * local) * 0.08
                mix += wave * attack * decay
            }
            return Float(mix * volume)
        }
    }
}
