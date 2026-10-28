//
//  OptionsMenuTests.swift
//  TempoTests
//

import AppKit
import SwiftUI
import Testing
@testable import Tempo

@MainActor
struct OptionsMenuTests {
    @Test func menuHasCustomRowsAndSeparators() {
        var selected: [String] = []
        let menu = OptionsMenu.makeMenu([
            .item(title: "timer", checked: true) { selected.append("timer") },
            .separator,
            .item(title: "quit", checked: false) { selected.append("quit") },
        ])
        #expect(menu.items.count == 3)
        #expect(menu.items[0].view != nil)
        #expect(menu.items[1].isSeparatorItem)
        #expect(menu.items[2].view != nil)
        #expect(selected.isEmpty)
    }

    @Test func stopwatchPanelIsShorterThanTimerPanel() throws {
        func height(of mode: TimerMode) throws -> CGFloat {
            let engine = TimerEngine()
            engine.setMode(mode)
            let renderer = ImageRenderer(content: ContentView(engine: engine))
            return try #require(renderer.nsImage).size.height
        }
        let timer = try height(of: .timer)
        let stopwatch = try height(of: .stopwatch)
        #expect(stopwatch < timer)
    }

    @Test func idleTitleShowsLastSetTime() {
        let engine = TimerEngine()
        engine.select(minutes: 25)
        #expect(engine.display() == "25:00")
        #expect(engine.display(compact: true) == "25m")
        engine.setMode(.stopwatch)
        #expect(engine.display() == "0:00")
    }
}
