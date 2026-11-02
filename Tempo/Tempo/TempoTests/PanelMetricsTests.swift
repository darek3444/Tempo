//
//  PanelMetricsTests.swift
//  TempoTests
//

import SwiftUI
import Testing
@testable import Tempo

@MainActor
struct PanelMetricsTests {
    @Test func titleIsLargerThanButtons() {
        #expect(PanelMetrics.titleFont > PanelMetrics.buttonFont)
        #expect(PanelMetrics.titleFont == 20)
        #expect(PanelMetrics.buttonFont == 15)
    }

    @Test func panelKeepsItsWidthWithLargerTitle() throws {
        let engine = TimerEngine()
        engine.select(minutes: 25)
        let renderer = ImageRenderer(content: ContentView(engine: engine))
        let image = try #require(renderer.nsImage)
        #expect(image.size.width == ContentView.width)
    }
}
