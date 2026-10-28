//
//  StatusItemController.swift
//  Tempo
//

import AppKit
import SwiftUI

private final class PanelWindow: NSPanel {
    override var canBecomeKey: Bool { true }
}

/// Napis w pasku menu i panel pod nim. Własne rozwiązanie zamiast MenuBarExtra,
/// bo tylko tak da się pewnie otworzyć panel programowo na koniec odliczania.
@MainActor
final class StatusItemController: NSObject {
    private(set) static var shared: StatusItemController?

    private let engine: TimerEngine
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let panel: PanelWindow
    private let hostingView: NSHostingView<ContentView>
    private var clickMonitor: Any?
    private var observers: [NSObjectProtocol] = []
    private var timer: Timer?

    var isPanelVisible: Bool { panel.isVisible }

    init(engine: TimerEngine) {
        self.engine = engine
        hostingView = NSHostingView(rootView: ContentView(engine: engine))
        panel = PanelWindow(
            contentRect: .zero,
            styleMask: [.borderless, .nonactivatingPanel],
            backing: .buffered,
            defer: false
        )
        super.init()
        Self.shared = self
        hostingView.rootView = ContentView(engine: engine, onSizeChange: { [weak self] size in
            self?.resizePanel(to: size)
        })

        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = false
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.appearance = NSAppearance(named: .darkAqua)

        let glass = NSGlassEffectView()
        glass.cornerRadius = 14
        glass.contentView = hostingView
        panel.contentView = glass

        statusItem.button?.target = self
        statusItem.button?.action = #selector(toggle)
        updateTitle()

        observers.append(NotificationCenter.default.addObserver(
            forName: NSWindow.didResignKeyNotification, object: panel, queue: .main
        ) { [weak self] _ in
            MainActor.assumeIsolated { self?.hidePanel() }
        })

        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated {
                self?.engine.refresh()
                self?.updateTitle()
            }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func showPanel() {
        guard !panel.isVisible, let buttonFrame = statusItem.button?.window?.frame else { return }
        panel.setContentSize(hostingView.fittingSize)
        let size = panel.frame.size
        let area = statusItem.button?.window?.screen?.visibleFrame ?? NSScreen.main?.visibleFrame ?? .zero
        let x = min(max(buttonFrame.midX - size.width / 2, area.minX + 8), area.maxX - size.width - 8)
        panel.setFrameOrigin(NSPoint(x: x, y: buttonFrame.minY - size.height - 4))
        panel.makeKeyAndOrderFront(nil)
        panel.makeFirstResponder(nil)

        clickMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            MainActor.assumeIsolated { self?.handleOutsideClick() }
        }
    }

    /// Panel zmienia wysokość razem z zawartością (np. stoper nie ma suwaka), górna krawędź zostaje.
    private func resizePanel(to size: CGSize) {
        guard size.width > 0, size.height > 0 else { return }
        let old = panel.frame
        let frame = NSRect(x: old.minX, y: old.maxY - size.height, width: size.width, height: size.height)
        guard frame != old else { return }
        panel.setFrame(frame, display: true)
    }

    func hidePanel() {
        guard panel.isVisible else { return }
        panel.orderOut(nil)
        if let clickMonitor { NSEvent.removeMonitor(clickMonitor) }
        clickMonitor = nil
    }

    @objc private func toggle() {
        if panel.isVisible { hidePanel() } else { showPanel() }
    }

    private func handleOutsideClick() {
        let mouse = NSEvent.mouseLocation
        if let buttonFrame = statusItem.button?.window?.frame, buttonFrame.contains(mouse) { return }
        hidePanel()
    }

    private func updateTitle() {
        let defaults = UserDefaults.standard
        let compact = defaults.string(forKey: "menuBarStyle") == "compact"
        let text = engine.display(compact: compact)
        let size = NSFont.menuBarFont(ofSize: 0).pointSize
        let font = NSFont.monospacedDigitSystemFont(ofSize: size, weight: .medium)
        statusItem.button?.attributedTitle = NSAttributedString(string: text, attributes: [.font: font])

        statusItem.button?.wantsLayer = true
        statusItem.button?.layer?.cornerRadius = 8
        statusItem.button?.layer?.borderWidth = defaults.bool(forKey: "increaseContrast") ? 1 : 0
        statusItem.button?.layer?.borderColor = NSColor.labelColor.withAlphaComponent(0.8).cgColor
    }
}
