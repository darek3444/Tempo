//
//  FloatingWindowController.swift
//  Tempo
//

import AppKit
import SwiftUI

/// Okienko nie ma żadnych kontrolek, więc cała jego powierzchnia może służyć do przeciągania.
final class DraggableHostingView<Content: View>: NSHostingView<Content> {
    override var mouseDownCanMoveWindow: Bool { true }
}

@MainActor
final class FloatingWindowController {
    private let panel: NSPanel
    private let defaults = UserDefaults.standard
    private var observers: [NSObjectProtocol] = []

    init(engine: TimerEngine) {
        let size = NSSize(width: FloatingView.size.width, height: FloatingView.size.height)
        panel = NSPanel(
            contentRect: NSRect(origin: .zero, size: size),
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        panel.level = .floating
        panel.isFloatingPanel = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.appearance = NSAppearance(named: .darkAqua)

        let glass = NSGlassEffectView()
        glass.cornerRadius = 18
        glass.tintColor = NSColor.black.withAlphaComponent(0.3)
        glass.contentView = DraggableHostingView(rootView: FloatingView(engine: engine))
        panel.contentView = glass
        panel.isMovableByWindowBackground = true
        panel.setFrameOrigin(initialOrigin(for: size))

        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.didMoveNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.savePosition() }
        })
        observers.append(NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification, object: nil, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.syncVisibility() }
        })
        syncVisibility()
    }

    private func syncVisibility() {
        let wanted = defaults.object(forKey: "showFloatingWindow") as? Bool ?? true
        if wanted && !panel.isVisible {
            panel.orderFrontRegardless()
        } else if !wanted && panel.isVisible {
            panel.orderOut(nil)
        }
    }

    private func savePosition() {
        defaults.set(Double(panel.frame.origin.x), forKey: "floatingWindowX")
        defaults.set(Double(panel.frame.origin.y), forKey: "floatingWindowY")
    }

    private func initialOrigin(for size: NSSize) -> NSPoint {
        if let x = defaults.object(forKey: "floatingWindowX") as? Double,
           let y = defaults.object(forKey: "floatingWindowY") as? Double {
            let saved = NSRect(origin: NSPoint(x: x, y: y), size: size)
            if NSScreen.screens.contains(where: { $0.visibleFrame.intersects(saved) }) {
                return saved.origin
            }
        }
        let area = NSScreen.main?.visibleFrame ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        return NSPoint(x: area.maxX - size.width - 24, y: area.maxY - size.height - 24)
    }
}
