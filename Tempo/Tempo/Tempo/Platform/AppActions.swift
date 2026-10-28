//
//  AppActions.swift
//  Tempo
//

import AppKit

@MainActor
enum AppActions {
    static func openSettings() {
        StatusItemController.shared?.hidePanel()
        SettingsWindowController.shared.show()
    }

    /// Tytuł zadania nie przetrwa wyłączenia aplikacji: czyścimy go przy wyjściu i przy każdym starcie
    /// (start łapie też zamknięcia inne niż przez menu, np. restart Maca).
    static func resetTaskTitle(_ defaults: UserDefaults = .standard) {
        defaults.set("", forKey: "taskTitle")
    }

    static func quit() {
        resetTaskTitle()
        NSApplication.shared.terminate(nil)
    }
}
