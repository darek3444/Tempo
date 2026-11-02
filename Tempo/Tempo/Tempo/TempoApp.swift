//
//  TempoApp.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

@main
struct TempoApp: App {
    @State private var engine: TimerEngine
    @State private var statusItem: StatusItemController
    @State private var floatingWindow: FloatingWindowController
    @State private var fullscreen: FullscreenWindowController

    init() {
        NSApplication.shared.appearance = NSAppearance(named: .darkAqua)
        AppActions.resetTaskTitle()
        let engine = TimerEngine()
        engine.select(minutes: 25)
        engine.onEvent = { event in
            Task { @MainActor in EndOfCountdown.handle(event) }
        }
        Notifier.setUp()
        _engine = State(initialValue: engine)
        _statusItem = State(initialValue: StatusItemController(engine: engine))
        _floatingWindow = State(initialValue: FloatingWindowController(engine: engine))
        _fullscreen = State(initialValue: FullscreenWindowController(engine: engine))
    }

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}
