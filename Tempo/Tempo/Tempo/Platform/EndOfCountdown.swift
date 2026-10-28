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
        StatusItemController.shared?.showPanel()
    }
}
