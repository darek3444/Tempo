//
//  FullscreenWindowController.swift
//  Tempo
//

import AppKit
import SwiftUI

/// Okno bez ramki, które może przyjmować klawisze (domyślnie okno borderless nie może).
final class FullscreenWindow: NSWindow {
    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { true }
}

@MainActor
final class FullscreenWindowController: NSObject {
    private(set) static var shared: FullscreenWindowController?

    private let engine: TimerEngine
    private var window: NSWindow?
    private var keyMonitor: Any?

    var isVisible: Bool { window?.isVisible ?? false }

    /// `registerAsShared: false` służy testom, żeby nie podmieniały kontrolera używanego przez aplikację.
    init(engine: TimerEngine, registerAsShared: Bool = true) {
        self.engine = engine
        super.init()
        if registerAsShared { Self.shared = self }
    }

    /// Okno na cały ekran, nad paskiem menu. Nie zmienia widoczności, więc da się je sprawdzić w teście.
    func makeWindow(on screen: NSScreen?) -> NSWindow {
        let frame = screen?.frame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let window = FullscreenWindow(
            contentRect: frame,
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.level = NSWindow.Level(rawValue: NSWindow.Level.mainMenu.rawValue + 2)
        window.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        window.isOpaque = true
        window.backgroundColor = .black
        window.hasShadow = false
        window.isReleasedWhenClosed = false
        window.appearance = NSAppearance(named: .darkAqua)
        let view = FullscreenView(
            engine: engine,
            onExit: { [weak self] in self?.hide() },
            onPlayPause: { [weak self] in self?.handleSpace() },
            onCancel: { [weak self] in self?.cancel() },
            onRestart: { [weak self] in self?.restart() }
        )
        let hosting = NSHostingView(rootView: view)
        hosting.frame = NSRect(origin: .zero, size: frame.size)
        hosting.autoresizingMask = [.width, .height]
        window.contentView = hosting
        window.setFrame(frame, display: false)
        return window
    }

    func show() {
        guard window == nil else { return }
        let screen = FloatingWindowController.shared?.currentScreen ?? NSScreen.main
        let window = makeWindow(on: screen)
        self.window = window
        StatusItemController.shared?.hidePanel()
        NSApp.activate(ignoringOtherApps: true)
        window.makeKeyAndOrderFront(nil)
        keyMonitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak self] event in
            let handled = MainActor.assumeIsolated {
                self?.handleKeyDown(keyCode: event.keyCode, modifiers: event.modifierFlags) ?? false
            }
            return handled ? nil : event
        }
    }

    func hide() {
        if let keyMonitor { NSEvent.removeMonitor(keyMonitor) }
        keyMonitor = nil
        window?.orderOut(nil)
        window = nil
    }

    func toggle() {
        if isVisible { hide() } else { show() }
    }

    /// Spacja przełącza start / pauza / wznów, Esc zamyka pełny ekran. Klawisze z Cmd, Ctrl i Opt są pomijane.
    func handleKeyDown(keyCode: UInt16, modifiers: NSEvent.ModifierFlags) -> Bool {
        guard modifiers.intersection([.command, .control, .option]).isEmpty else { return false }
        switch keyCode {
        case 49:
            handleSpace()
            return true
        case 53:
            hide()
            return true
        default:
            return false
        }
    }

    func handleSpace() {
        AlarmPlayer.shared.stop()
        engine.togglePlayPause()
    }

    func cancel() {
        AlarmPlayer.shared.stop()
        engine.cancel()
    }

    func restart() {
        AlarmPlayer.shared.stop()
        engine.restart()
    }
}
