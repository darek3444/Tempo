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
    @Test func floatingWindowIsConfiguredToBeDraggable() async throws {
        try await Task.sleep(for: .seconds(2))
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })
        #expect(window.isMovableByWindowBackground)
        let glass = try #require(window.contentView as? NSGlassEffectView)
        #expect(glass.contentView?.mouseDownCanMoveWindow == true)
    }
}
