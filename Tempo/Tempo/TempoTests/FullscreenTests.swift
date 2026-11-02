//
//  FullscreenTests.swift
//  TempoTests
//

import AppKit
import Foundation
import SwiftUI
import Testing
@testable import Tempo

struct FullscreenThemeTests {
    @Test func catalogHasThreeDarkThemes() {
        #expect(FullscreenTheme.allCases.map(\.rawValue) == ["onyx", "gold", "midnight"])
        #expect(FullscreenTheme.allCases.map(\.title) == ["Onyx", "Gold", "Midnight"])
        for theme in FullscreenTheme.allCases {
            #expect(Strings.all.contains(theme.title))
        }
    }

    @Test func colorsMatchTheDesign() {
        #expect(FullscreenTheme.onyx.backgroundHex == 0x000000 && FullscreenTheme.onyx.digitsHex == 0xFFFFFF)
        #expect(FullscreenTheme.gold.backgroundHex == 0x14130F && FullscreenTheme.gold.digitsHex == 0xF2CE6B)
        #expect(FullscreenTheme.midnight.backgroundHex == 0x0B1426 && FullscreenTheme.midnight.digitsHex == 0xE6F0FF)
    }

    @Test func contrastIsReadable() {
        for theme in FullscreenTheme.allCases {
            #expect(FullscreenTheme.contrast(theme.backgroundHex, theme.digitsHex) >= 7, "\(theme.title): cyfry")
            #expect(FullscreenTheme.contrast(theme.backgroundHex, theme.secondaryHex) >= 4.5, "\(theme.title): tekst pomocniczy")
        }
        #expect(FullscreenTheme.contrast(0x000000, 0xFFFFFF) > 20.9)
    }

    @Test func storedValueFallsBackToOnyx() {
        let suite = UserDefaults(suiteName: "tempo.tests.fullscreentheme")!
        defer { suite.removePersistentDomain(forName: "tempo.tests.fullscreentheme") }
        #expect(FullscreenTheme.stored(suite) == .onyx)
        suite.set("midnight", forKey: FullscreenTheme.storageKey)
        #expect(FullscreenTheme.stored(suite) == .midnight)
        suite.set("nonsense", forKey: FullscreenTheme.storageKey)
        #expect(FullscreenTheme.stored(suite) == .onyx)
    }
}

struct TogglePlayPauseTests {
    private func engine() -> TimerEngine {
        let engine = TimerEngine()
        engine.select(minutes: 5)
        return engine
    }

    @Test func idleTimerStartsThenPausesThenResumes() {
        let engine = engine()
        engine.togglePlayPause()
        #expect(engine.state == .running)
        engine.togglePlayPause()
        #expect(engine.state == .paused)
        engine.togglePlayPause()
        #expect(engine.state == .running)
    }

    @Test func finishedTimerStartsAgainWithTheSameDuration() {
        var current = Date(timeIntervalSince1970: 1_000)
        let engine = TimerEngine(now: { current })
        engine.select(minutes: 1)
        engine.start(minutes: 1)
        current = current.addingTimeInterval(61)
        engine.refresh()
        #expect(engine.state == .finished)
        engine.togglePlayPause()
        #expect(engine.state == .running)
        #expect(engine.duration == 60)
    }

    @Test func timerWithoutDurationDoesNothing() {
        let engine = TimerEngine()
        engine.togglePlayPause()
        #expect(engine.state == .idle)
    }

    @Test func stopwatchStartsPausesAndResumes() {
        let engine = TimerEngine()
        engine.setMode(.stopwatch)
        engine.togglePlayPause()
        #expect(engine.state == .running)
        engine.togglePlayPause()
        #expect(engine.state == .paused)
        engine.togglePlayPause()
        #expect(engine.state == .running)
    }
}

@MainActor
@Suite(.serialized)
struct FullscreenControllerTests {
    private func controller() -> (FullscreenWindowController, TimerEngine) {
        let engine = TimerEngine()
        engine.select(minutes: 5)
        return (FullscreenWindowController(engine: engine, registerAsShared: false), engine)
    }

    @Test func spaceTogglesAndIsConsumed() {
        let (controller, engine) = controller()
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: []) == true)
        #expect(engine.state == .running)
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: []) == true)
        #expect(engine.state == .paused)
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: []) == true)
        #expect(engine.state == .running)
    }

    @Test func spaceStartsAfterFinishedTimerAndInIdle() {
        let (controller, engine) = controller()
        controller.handleSpace()
        #expect(engine.state == .running)
        engine.cancel()
        #expect(engine.state == .idle)
        controller.handleSpace()
        #expect(engine.state == .running)
    }

    @Test func otherKeysAndShortcutsAreIgnored() {
        let (controller, engine) = controller()
        #expect(controller.handleKeyDown(keyCode: 0, modifiers: []) == false)
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: [.command]) == false)
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: [.control]) == false)
        #expect(controller.handleKeyDown(keyCode: 49, modifiers: [.option]) == false)
        #expect(engine.state == .idle)
    }

    @Test func escapeIsConsumedEvenWhenHidden() {
        let (controller, _) = controller()
        #expect(controller.handleKeyDown(keyCode: 53, modifiers: []) == true)
        #expect(controller.isVisible == false)
    }

    @Test func cancelAndRestartDriveTheEngine() {
        let (controller, engine) = controller()
        controller.handleSpace()
        controller.restart()
        #expect(engine.state == .running)
        controller.cancel()
        #expect(engine.state == .idle)
    }

    @Test func windowCoversTheWholeScreenAboveTheMenuBar() throws {
        let (controller, _) = controller()
        let screen = try #require(NSScreen.main)
        let window = controller.makeWindow(on: screen)
        #expect(window.frame == screen.frame)
        #expect(window.styleMask == [.borderless])
        #expect(window.level.rawValue > NSWindow.Level.mainMenu.rawValue)
        #expect(window.canBecomeKey)
        #expect(window.collectionBehavior.contains(.canJoinAllSpaces))
        #expect(window.isVisible == false)
    }

    @Test func endOfCountdownSkipsPanelInFullscreen() {
        #expect(EndOfCountdown.shouldOpenPanel(fullscreenVisible: true) == false)
        #expect(EndOfCountdown.shouldOpenPanel(fullscreenVisible: false) == true)
    }

    @Test func fullscreenButtonSitsInTopRightCorner() {
        let frame = FloatingMetrics.fullscreenButtonFrame(scale: 1, windowSize: CGSize(width: 140, height: 58))
        #expect(frame.maxX == 116 && frame.maxY == 50 && frame.width == 14)
        let big = FloatingMetrics.fullscreenButtonFrame(scale: 2, windowSize: CGSize(width: 280, height: 116))
        #expect(big.maxX == 248 && big.maxY == 100)
        // Nie wchodzi w uchwyt rozciągania w prawym górnym rogu.
        #expect(frame.maxX <= 140 - ResizeHandleView.size)
    }

    @Test func viewRendersInEveryThemeAndState() throws {
        let (_, engine) = controller()
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: FullscreenTheme.storageKey)
        defer {
            if let saved { defaults.set(saved, forKey: FullscreenTheme.storageKey) } else { defaults.removeObject(forKey: FullscreenTheme.storageKey) }
        }
        for theme in FullscreenTheme.allCases {
            defaults.set(theme.rawValue, forKey: FullscreenTheme.storageKey)
            for running in [false, true] {
                if running { engine.togglePlayPause() }
                let renderer = ImageRenderer(content: FullscreenView(engine: engine).frame(width: 1440, height: 900))
                let image = try #require(renderer.cgImage)
                #expect(image.width > 0)
            }
            engine.cancel()
        }
    }
}
