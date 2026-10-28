//
//  MenuBarLabel.swift
//  Tempo
//

import Combine
import SwiftUI

struct MenuBarLabel: View {
    let engine: TimerEngine
    let style: String

    @State private var tick = Date()

    var body: some View {
        Text(title)
            .font(Font.body.weight(.medium).monospacedDigit())
            .onReceive(Timer.publish(every: 1, on: .main, in: .common).autoconnect()) { now in
                engine.refresh()
                tick = now
            }
    }

    private var title: String {
        _ = tick
        if engine.state == .idle { return "tempo" }
        let left = engine.remaining()
        return style == "compact" ? TimeFormat.compact(left) : TimeFormat.expanded(left)
    }
}
