//
//  TempoApp.swift
//  Tempo
//
//  Created by Darek Strzepek on 28/10/2026.
//

import SwiftUI

@main
struct TempoApp: App {
    var body: some Scene {
        MenuBarExtra {
            ContentView()
        } label: {
            Text("tempo")
        }
        .menuBarExtraStyle(.window)
    }
}
