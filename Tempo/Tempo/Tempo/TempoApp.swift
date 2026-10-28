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
    @State private var floatingWindow: FloatingWindowController
    @AppStorage("menuBarStyle") private var menuBarStyle = "expanded"

    init() {
        let engine = TimerEngine()
        _engine = State(initialValue: engine)
        _floatingWindow = State(initialValue: FloatingWindowController(engine: engine))
    }

    var body: some Scene {
        MenuBarExtra {
            ContentView(engine: engine)
        } label: {
            MenuBarLabel(engine: engine, style: menuBarStyle)
        }
        .menuBarExtraStyle(.window)
    }
}
