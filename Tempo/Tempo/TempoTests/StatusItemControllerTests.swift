//
//  StatusItemControllerTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

@MainActor
@Suite(.serialized)
struct StatusItemControllerTests {
    @Test func secondaryClickAfterFinishStartsNextTimer() async throws {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        let engine = controller.engine
        engine.onEvent = nil
        engine.setMode(.timer)
        engine.start(minutes: 0.01)
        let duration = engine.duration

        controller.handleSecondaryClick()
        #expect(engine.state == .running)

        try await Task.sleep(for: .seconds(1))
        engine.refresh()
        #expect(engine.state == .finished)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        #expect(engine.duration == duration)

        engine.cancel()
        engine.select(minutes: 25)
    }

    @Test func panelOpensAndClosesProgrammatically() async throws {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        #expect(!controller.isPanelVisible)

        controller.showPanel()
        try await Task.sleep(for: .seconds(1))
        #expect(controller.isPanelVisible)

        let window = NSApp.windows.first { NSStringFromClass(type(of: $0)).contains("PanelWindow") }
        if let view = window?.contentView,
           let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
            view.cacheDisplay(in: view.bounds, to: rep)
            if let png = rep.representation(using: .png, properties: [:]) {
                Attachment.record(png, named: "real-panel.png")
            }
            Attachment.record("frame=\(window!.frame) level=\(window!.level.rawValue)", named: "real-panel.txt")
        }

        controller.hidePanel()
        #expect(!controller.isPanelVisible)
    }
}
