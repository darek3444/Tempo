//
//  AlarmPlayer.swift
//  Tempo
//

import AppKit

@MainActor
final class AlarmPlayer {
    static let shared = AlarmPlayer()

    private var sound: NSSound?
    private var muteTask: Task<Void, Never>?

    func play() {
        stop()
        let defaults = UserDefaults.standard
        let volume = defaults.object(forKey: "alarmVolume") as? Double ?? 0.8
        let autoMute = defaults.object(forKey: "autoMuteAfter5s") as? Bool ?? true
        guard let sound = NSSound(data: BeepSound.wavData()) else { return }
        sound.volume = Float(volume)
        sound.loops = true
        sound.play()
        self.sound = sound
        if autoMute {
            muteTask = Task { [weak self] in
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled { self?.stop() }
            }
        }
    }

    func stop() {
        muteTask?.cancel()
        muteTask = nil
        sound?.stop()
        sound = nil
    }
}

/// Szybkie pikanie: trzy krótkie tony, krótka cisza, w pętli. Generowane w kodzie, bez plików audio.
enum BeepSound {
    static let sampleRate = 44_100

    static func wavData() -> Data {
        var samples: [Int16] = []
        func tone(milliseconds: Int, frequency: Double) {
            let count = sampleRate * milliseconds / 1000
            for i in 0..<count {
                let envelope = sin(Double.pi * Double(i) / Double(count))
                let value = sin(2 * Double.pi * frequency * Double(i) / Double(sampleRate)) * envelope * 0.6
                samples.append(Int16(value * Double(Int16.max)))
            }
        }
        func silence(milliseconds: Int) {
            samples += Array(repeating: 0, count: sampleRate * milliseconds / 1000)
        }
        for _ in 0..<3 {
            tone(milliseconds: 60, frequency: 1800)
            silence(milliseconds: 60)
        }
        silence(milliseconds: 400)

        let dataSize = UInt32(samples.count * 2)
        var data = Data()
        func append(_ text: String) { data.append(contentsOf: Array(text.utf8)) }
        func append32(_ value: UInt32) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        func append16(_ value: UInt16) { withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) } }
        append("RIFF")
        append32(36 + dataSize)
        append("WAVE")
        append("fmt ")
        append32(16)
        append16(1)
        append16(1)
        append32(UInt32(sampleRate))
        append32(UInt32(sampleRate * 2))
        append16(2)
        append16(16)
        append("data")
        append32(dataSize)
        for sample in samples { append16(UInt16(bitPattern: sample)) }
        return data
    }
}
