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
    private func prepared() async throws -> (StatusItemController, TimerEngine) {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        let engine = controller.engine
        engine.onEvent = nil
        engine.cancel()
        engine.setMode(.timer)
        engine.select(minutes: 25)
        return (controller, engine)
    }

    @Test func secondaryClickTogglesTimerStartPauseResume() async throws {
        let (controller, engine) = try await prepared()
        engine.select(minutes: 7)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        #expect(engine.duration == 420)

        controller.handleSecondaryClick()
        #expect(engine.state == .paused)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)

        engine.cancel()
        engine.select(minutes: 25)
    }

    @Test func secondaryClickFlashesTheButtonAndFadesOut() async throws {
        let (controller, engine) = try await prepared()
        #expect(controller.flashLayer.opacity == 0)

        controller.handleSecondaryClick()
        #expect(controller.flashLayer.opacity == 1)
        #expect(controller.flashLayer.superlayer != nil)
        #expect(controller.flashLayer.frame.width > 0)

        try await Task.sleep(for: .seconds(0.5))
        #expect(controller.flashLayer.opacity == 0)

        engine.cancel()
        engine.select(minutes: 25)
    }

    @Test func secondaryClickAfterFinishStartsNextTimerWithSameDuration() async throws {
        let (controller, engine) = try await prepared()
        engine.start(minutes: 0.01)
        let duration = engine.duration
        try await Task.sleep(for: .seconds(1))
        engine.refresh()
        #expect(engine.state == .finished)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        #expect(engine.duration == duration)

        engine.cancel()
        engine.select(minutes: 25)
    }

    @Test func secondaryClickTogglesStopwatch() async throws {
        let (controller, engine) = try await prepared()
        engine.setMode(.stopwatch)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        controller.handleSecondaryClick()
        #expect(engine.state == .paused)
        controller.handleSecondaryClick()
        #expect(engine.state == .running)

        engine.cancel()
        engine.setMode(.timer)
        engine.select(minutes: 25)
    }

    @Test func realRightClickEventTogglesOnceNotTwice() async throws {
        let (controller, engine) = try await prepared()
        let window = try #require(controller.statusWindow)

        func send(_ type: NSEvent.EventType) throws {
            let event = try #require(NSEvent.mouseEvent(
                with: type, location: NSPoint(x: 10, y: 10), modifierFlags: [],
                timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil,
                eventNumber: 0, clickCount: 1, pressure: 1
            ))
            // Przez NSApp.sendEvent monitor przechwytuje zdarzenie. Bezpośrednie window.sendEvent blokuje wątek.
            NSApp.sendEvent(event)
        }

        try send(.rightMouseDown)
        try send(.rightMouseUp)
        try await Task.sleep(for: .milliseconds(500))
        #expect(engine.state == .running)

        try await Task.sleep(for: .milliseconds(400))
        try send(.rightMouseDown)
        try send(.rightMouseUp)
        try await Task.sleep(for: .milliseconds(500))
        #expect(engine.state == .paused)

        engine.cancel()
        engine.select(minutes: 25)
    }

    @Test func panelOpensAndClosesProgrammatically() async throws {
        let (controller, _) = try await prepared()
        #expect(!controller.isPanelVisible)

        controller.showPanel()
        // Bez czekania: panel chowa się po utracie fokusu, a przy używanym Macu system może go zabrać w każdej chwili.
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
