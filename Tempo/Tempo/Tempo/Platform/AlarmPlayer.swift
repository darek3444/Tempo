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
        guard let sound = NSSound(named: "Glass") else { return }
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
