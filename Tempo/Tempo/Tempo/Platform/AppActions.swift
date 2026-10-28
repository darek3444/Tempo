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

    static func quit() {
        NSApplication.shared.terminate(nil)
    }
}
