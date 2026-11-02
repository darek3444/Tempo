//
//  EndOfCountdown.swift
//  Tempo
//

import Foundation

@MainActor
enum EndOfCountdown {
    static func handle(_ event: TimerEvent) {
        let taskTitle = UserDefaults.standard.string(forKey: "taskTitle") ?? ""
        AlarmPlayer.shared.play()
        Notifier.send(title: event.notificationTitle, body: taskTitle)
        if shouldOpenPanel(fullscreenVisible: FullscreenWindowController.shared?.isVisible ?? false) {
            StatusItemController.shared?.showPanel()
        }
    }

    /// W pełnym ekranie licznik i tak widać, więc panel z paska menu się nie otwiera.
    static func shouldOpenPanel(fullscreenVisible: Bool) -> Bool { !fullscreenVisible }
}
