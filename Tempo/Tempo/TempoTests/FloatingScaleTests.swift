//
//  FloatingScaleTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

struct FloatingMetricsTests {
    @Test func scaleIsClampedToAllowedRange() {
        #expect(FloatingMetrics.clamp(0.1) == 0.6)
        #expect(FloatingMetrics.clamp(1) == 1)
        #expect(FloatingMetrics.clamp(9) == 3)
    }

    @Test func baseScaleGivesBaseSize() {
        let size = FloatingMetrics.size(scale: 1)
        #expect(size.width == 140 && size.height == 58)
    }

    @Test func sizeGrowsAndShrinksProportionally() {
        let double = FloatingMetrics.size(scale: 2)
        #expect(double.width == 280 && double.height == 116)
        let small = FloatingMetrics.size(scale: 0.6)
        #expect(small.width == 84 && small.height == 35)
        let tooBig = FloatingMetrics.size(scale: 10)
        #expect(tooBig.width == 420)
    }

    @Test func fontsRadiusAndPaddingScaleTogether() {
        #expect(FloatingMetrics.counterFont(scale: 2) == 66)
        #expect(FloatingMetrics.titleFont(scale: 2) == 20)
        #expect(FloatingMetrics.cornerRadius(scale: 2) == 36)
        #expect(FloatingMetrics.padding(scale: 2) == 24)
    }

    @Test func closeButtonStaysInTopLeftCorner() {
        let frame = FloatingMetrics.closeFrame(scale: 1, windowHeight: 58)
        #expect(frame.minX == 8 && frame.maxY == 50)
        let big = FloatingMetrics.closeFrame(scale: 2, windowHeight: 116)
        #expect(big.minX == 16 && big.maxY == 100 + 0)
    }
}

@MainActor
@Suite(.serialized)
struct FloatingScaleControllerTests {
    private func controller() async throws -> FloatingWindowController {
        try await Task.sleep(for: .seconds(2))
        return try #require(FloatingWindowController.shared)
    }

    @Test func settingScaleResizesWindowAndKeepsTopLeftCorner() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        let window = try #require(NSApp.windows.first { $0.level == .floating && $0 is NSPanel })

        controller.setScale(1)
        let topLeftBefore = NSPoint(x: window.frame.minX, y: window.frame.maxY)

        controller.setScale(2)
        #expect(controller.windowSize.width == 280)
        #expect(controller.windowSize.height == 116)
        #expect(window.frame.minX == topLeftBefore.x)
        #expect(window.frame.maxY == topLeftBefore.y)

        controller.setScale(0.6)
        #expect(controller.windowSize.width == 84)
        #expect(window.frame.maxY == topLeftBefore.y)

        controller.setScale(1)
    }

    @Test func scaleBeyondLimitsIsClamped() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(50)
        #expect(controller.scale == 3)
        #expect(controller.windowSize.width == 420)
        controller.setScale(0)
        #expect(controller.scale == 0.6)
        controller.setScale(1)
    }

    @Test func pinchChangesScaleRelativeToCurrent() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(1)
        controller.handleMagnify(0.5)
        #expect(abs(controller.scale - 1.5) < 0.001)
        controller.handleMagnify(-0.5)
        #expect(abs(controller.scale - 0.75) < 0.001)
        controller.handleMagnify(10)
        #expect(controller.scale == 3)
        controller.setScale(1)
    }

    @Test func slidersChangeInSettingsResizesWindow() async throws {
        let controller = try await controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        controller.setScale(1)
        // Tak zmienia się wartość, gdy ktoś przesuwa suwak w ustawieniach (zapis bezpośrednio do UserDefaults).
        defaults.set(1.5, forKey: "floatingWindowScale")
        try await Task.sleep(for: .seconds(0.5))
        #expect(controller.windowSize.width == 210)
        controller.setScale(1)
    }
}
