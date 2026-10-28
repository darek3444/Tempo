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
    @AppStorage("menuBarStyle") private var menuBarStyle = "expanded"

    init() {
        let engine = TimerEngine()
        #if DEBUG
        engine.start(minutes: 1) // tymczasowe, usunąć w etapie 4
        #endif
        _engine = State(initialValue: engine)
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            MenuBarLabel(engine: engine, style: menuBarStyle)
        }
        .menuBarExtraStyle(.window)
    }
}
