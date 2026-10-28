//
//  WindowDragTests.swift
//  TempoTests
//
//  Prawdziwego przeciągnięcia myszą nie da się tu zasymulować, więc sprawdzamy konfigurację.
//

import AppKit
import Testing
@testable import Tempo

@MainActor
struct WindowDragTests {
    @Test func floatingWindowIsDraggableAndHasCloseButton() async throws {
        try await Task.sleep(for: .seconds(2))
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        #expect(window.isMovableByWindowBackground)
        let container = try #require(window.contentView)
        let hosting = container.subviews.first { $0.mouseDownCanMoveWindow }
        #expect(hosting != nil)
        let close = container.subviews.compactMap { $0 as? NSButton }.first
        let button = try #require(close)
        #expect(!button.mouseDownCanMoveWindow)

        if let rep = container.bitmapImageRepForCachingDisplay(in: container.bounds) {
            container.cacheDisplay(in: container.bounds, to: rep)
            if let png = rep.representation(using: .png, properties: [:]) {
                Attachment.record(png, named: "floating-real.png")
            }
        }
    }

    @Test func floatingWindowIsHiddenAtLaunch() {
        let suite = UserDefaults(suiteName: "tempo.tests.launch")!
        defer { suite.removePersistentDomain(forName: "tempo.tests.launch") }

        suite.set(true, forKey: "showFloatingWindow")
        FloatingWindowController.resetVisibilityOnLaunch(suite)
        #expect(suite.bool(forKey: "showFloatingWindow") == false)

        suite.removeObject(forKey: "showFloatingWindow")
        FloatingWindowController.resetVisibilityOnLaunch(suite)
        #expect(suite.object(forKey: "showFloatingWindow") as? Bool == false)
    }

    @Test func closeButtonAppearsOnlyOnHover() async throws {
        try await Task.sleep(for: .seconds(2))
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        let container = try #require(window.contentView as? HoverContainerView)
        let button = try #require(container.subviews.compactMap { $0 as? NSButton }.first)
        #expect(button.alphaValue == 0)

        container.onHoverChange?(true)
        try await Task.sleep(for: .seconds(0.5))
        #expect(button.alphaValue == 1)

        container.onHoverChange?(false)
        try await Task.sleep(for: .seconds(0.5))
        #expect(button.alphaValue == 0)
    }

    @Test func closeButtonHidesFloatingWindowSetting() async throws {
        try await Task.sleep(for: .seconds(2))
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "showFloatingWindow")
        defer {
            if let saved { defaults.set(saved, forKey: "showFloatingWindow") } else { defaults.removeObject(forKey: "showFloatingWindow") }
        }
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        let button = try #require(window.contentView?.subviews.compactMap { $0 as? NSButton }.first)
        defaults.set(true, forKey: "showFloatingWindow")
        button.performClick(nil)
        #expect(defaults.bool(forKey: "showFloatingWindow") == false)
    }
}
