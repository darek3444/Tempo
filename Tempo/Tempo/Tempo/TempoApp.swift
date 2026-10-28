//
//  TempoApp.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

@main
struct TempoApp: App {
    @State private var engine = TimerEngine()
    @AppStorage("menuBarStyle") private var menuBarStyle = "expanded"

    var body: some Scene {
        MenuBarExtra {
            ContentView(engine: engine)
        } label: {
            MenuBarLabel(engine: engine, style: menuBarStyle)
        }
        .menuBarExtraStyle(.window)
    }
}
