//
//  StatusItemControllerTests.swift
//  TempoTests
//

import AppKit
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

    @Test func contrastBorderSnapshot() async throws {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "increaseContrast")
        defaults.set(true, forKey: "increaseContrast")
        defer {
            if let saved { defaults.set(saved, forKey: "increaseContrast") } else { defaults.removeObject(forKey: "increaseContrast") }
        }
        try await Task.sleep(for: .seconds(1.5))
        let view = try #require(controller.statusWindow?.contentView)
        let rep = try #require(view.bitmapImageRepForCachingDisplay(in: view.bounds))
        view.cacheDisplay(in: view.bounds, to: rep)
        if let png = rep.representation(using: .png, properties: [:]) {
            Attachment.record(png, named: "status-contrast.png")
        }
        Attachment.record("size=\(view.bounds.size)", named: "status-contrast.txt")
    }

    @Test func secondaryClickStartsFromIdleInBothModes() async throws {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        let engine = controller.engine
        engine.onEvent = nil

        engine.setMode(.timer)
        engine.select(minutes: 7)
        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        #expect(engine.duration == 420)

        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        engine.cancel()

        engine.setMode(.stopwatch)
        controller.handleSecondaryClick()
        #expect(engine.state == .running)
        engine.cancel()

        engine.setMode(.timer)
        engine.select(minutes: 25)
    }

    @Test func realRightClickEventOnStatusButtonStartsNextTimer() async throws {
        try await Task.sleep(for: .seconds(2))
        let controller = try #require(StatusItemController.shared)
        let engine = controller.engine
        engine.onEvent = nil
        engine.setMode(.timer)
        engine.start(minutes: 0.01)
        try await Task.sleep(for: .seconds(1))
        engine.refresh()
        #expect(engine.state == .finished)

        let window = try #require(controller.statusWindow)
        let event = try #require(NSEvent.mouseEvent(
            with: .rightMouseDown, location: NSPoint(x: 10, y: 10), modifierFlags: [],
            timestamp: ProcessInfo.processInfo.systemUptime,
            windowNumber: window.windowNumber, context: nil,
            eventNumber: 0, clickCount: 1, pressure: 1
        ))
        // Zdarzenie przechodzi przez NSApp.sendEvent, gdzie monitor je przechwytuje (okno paska nie dostaje go wcale).
        NSApp.sendEvent(event)
        try await Task.sleep(for: .milliseconds(500))
        let state = engine.state
        engine.cancel()
        engine.select(minutes: 25)
        #expect(state == .running)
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
