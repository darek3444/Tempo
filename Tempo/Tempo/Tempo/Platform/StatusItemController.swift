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

        panel.level = .statusBar
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.hidesOnDeactivate = false
        panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary]
        panel.appearance = NSAppearance(named: .darkAqua)

        let background = NSVisualEffectView()
        background.material = .hudWindow
        background.blendingMode = .behindWindow
        background.state = .active
        background.wantsLayer = true
        background.layer?.cornerRadius = 16
        background.layer?.masksToBounds = true
        hostingView.translatesAutoresizingMaskIntoConstraints = false
        background.addSubview(hostingView)
        NSLayoutConstraint.activate([
            hostingView.leadingAnchor.constraint(equalTo: background.leadingAnchor),
            hostingView.trailingAnchor.constraint(equalTo: background.trailingAnchor),
            hostingView.topAnchor.constraint(equalTo: background.topAnchor),
            hostingView.bottomAnchor.constraint(equalTo: background.bottomAnchor),
        ])
        panel.contentView = background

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
        let style = UserDefaults.standard.string(forKey: "menuBarStyle") ?? "expanded"
        let text: String
        if engine.state == .idle {
            text = "tempo"
        } else {
            let left = engine.remaining()
            text = style == "compact" ? TimeFormat.compact(left) : TimeFormat.expanded(left)
        }
        let size = NSFont.menuBarFont(ofSize: 0).pointSize
        let font = NSFont.monospacedDigitSystemFont(ofSize: size, weight: .medium)
        statusItem.button?.attributedTitle = NSAttributedString(string: text, attributes: [.font: font])

        let contrast = UserDefaults.standard.bool(forKey: "increaseContrast")
        statusItem.button?.wantsLayer = true
        statusItem.button?.layer?.cornerRadius = 6
        statusItem.button?.layer?.borderWidth = contrast ? 1 : 0
        statusItem.button?.layer?.borderColor = NSColor.labelColor.withAlphaComponent(0.8).cgColor
    }
}
