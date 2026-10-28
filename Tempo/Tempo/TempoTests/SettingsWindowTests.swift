//
//  SettingsWindowTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

@MainActor
struct SettingsWindowTests {
    @Test func settingsWindowOpensAndRenders() async throws {
        let controller = SettingsWindowController.shared
        controller.show()
        try await Task.sleep(for: .seconds(1))
        #expect(controller.isVisible)

        let window = NSApp.windows.first { $0.contentViewController != nil && $0.styleMask.contains(.titled) && $0.isVisible }
        if let view = window?.contentView,
           let rep = view.bitmapImageRepForCachingDisplay(in: view.bounds) {
            view.cacheDisplay(in: view.bounds, to: rep)
            if let png = rep.representation(using: .png, properties: [:]) {
                Attachment.record(png, named: "settings.png")
            }
        }
        controller.close()
        #expect(!controller.isVisible)
    }
}
