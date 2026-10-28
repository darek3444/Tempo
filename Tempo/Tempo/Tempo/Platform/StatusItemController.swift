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

    let engine: TimerEngine
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private let panel: PanelWindow
    private let hostingView: NSHostingView<ContentView>
    private var clickMonitor: Any?
    private var rightClickMonitor: Any?
    private var lastSecondaryClick = Date.distantPast
    private var observers: [NSObjectProtocol] = []
    private var timer: Timer?
    private let contrastBorder = CALayer()
    let flashLayer: CALayer = {
        let layer = CALayer()
        layer.opacity = 0
        return layer
    }()

    var isPanelVisible: Bool { panel.isVisible }
    var statusWindow: NSWindow? { statusItem.button?.window }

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
        glass.autoresizingMask = [.width, .height]
        // Okno jest prostokątne, więc zaokrąglenie obcinamy też na zewnątrz szkła (bez szarych rogów).
        let container = NSView()
        container.wantsLayer = true
        container.layer?.cornerRadius = 14
        container.layer?.masksToBounds = true
        glass.frame = container.bounds
        container.addSubview(glass)
        panel.contentView = container

        statusItem.button?.target = self
        statusItem.button?.action = #selector(buttonClicked)
        statusItem.button?.sendAction(on: [.leftMouseUp, .rightMouseDown, .rightMouseUp])

        // Przycisk paska nie zawsze dostaje prawy klik, więc łapiemy go monitorem zdarzeń naszej aplikacji.
        rightClickMonitor = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown, .rightMouseUp]) { [weak self] event in
            guard let self, event.window === self.statusWindow else { return event }
            if event.type == .rightMouseDown {
                MainActor.assumeIsolated { self.secondaryClickReceived() }
            }
            return nil
        }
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

    @objc private func buttonClicked() {
        let eventType = NSApp.currentEvent?.type
        let isSecondaryClick = eventType == .rightMouseUp || eventType == .rightMouseDown
            || NSApp.currentEvent?.modifierFlags.contains(.control) == true
        if isSecondaryClick {
            secondaryClickReceived()
        } else if panel.isVisible {
            hidePanel()
        } else {
            showPanel()
        }
    }

    /// Jedno kliknięcie może dojść dwiema drogami (monitor i akcja przycisku), a prawy klik jest
    /// przełącznikiem, więc kliknięcia w odstępie krótszym niż 0,3 s liczymy jako jedno.
    private func secondaryClickReceived() {
        let now = Date()
        guard now.timeIntervalSince(lastSecondaryClick) > 0.3 else { return }
        lastSecondaryClick = now
        handleSecondaryClick()
    }

    /// Prawy klik (dwa palce) w napis przełącza: z bezczynności i po końcu startuje (timer z ostatnim
    /// czasem albo stoper), gdy biegnie, zatrzymuje, gdy jest wstrzymany, wznawia.
    func handleSecondaryClick() {
        switch engine.state {
        case .running:
            engine.pause()
        case .paused:
            engine.resume()
        case .idle, .finished:
            switch engine.mode {
            case .timer:
                guard engine.duration > 0 else { return }
                AlarmPlayer.shared.stop()
                hidePanel()
                engine.start(minutes: engine.duration / 60)
            case .stopwatch:
                AlarmPlayer.shared.stop()
                hidePanel()
                engine.startStopwatch()
            }
        }
        flashButton()
    }

    /// Błysk podświetlenia jak przy lewym kliknięciu. Systemowe highlight(true) na tym przycisku
    /// nic nie pokazuje przy prawym kliknięciu, więc rysujemy własną półprzezroczystą warstwę.
    private func flashButton() {
        guard let button = statusItem.button else { return }
        button.wantsLayer = true
        if flashLayer.superlayer == nil { button.layer?.addSublayer(flashLayer) }
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        flashLayer.frame = button.bounds
        flashLayer.cornerRadius = 6
        flashLayer.backgroundColor = NSColor.labelColor.withAlphaComponent(0.25).cgColor
        flashLayer.opacity = 1
        CATransaction.commit()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.flashLayer.opacity = 0
        }
    }

    private func handleOutsideClick() {
        let mouse = NSEvent.mouseLocation
        if let buttonFrame = statusItem.button?.window?.frame, buttonFrame.contains(mouse) { return }
        hidePanel()
    }

    private func updateTitle() {
        let defaults = UserDefaults.standard
        let compact = defaults.string(forKey: "menuBarStyle") == "compact"
        let contrast = defaults.bool(forKey: "increaseContrast")
        let text = engine.display(compact: compact)
        let size = NSFont.menuBarFont(ofSize: 0).pointSize - 1.5
        let font = NSFont.monospacedDigitSystemFont(ofSize: size, weight: .medium)
        statusItem.button?.attributedTitle = NSAttributedString(string: text, attributes: [.font: font])

        if let button = statusItem.button {
            button.wantsLayer = true
            if contrastBorder.superlayer == nil { button.layer?.addSublayer(contrastBorder) }
            let height: CGFloat = 15
            let width = min(button.attributedTitle.size().width + 14, button.bounds.width - 2)
            contrastBorder.frame = CGRect(
                x: (button.bounds.width - width) / 2, y: (button.bounds.height - height) / 2,
                width: width, height: height
            )
            contrastBorder.cornerRadius = 6
            contrastBorder.borderWidth = 1
            contrastBorder.borderColor = NSColor.labelColor.withAlphaComponent(0.75).cgColor
            contrastBorder.isHidden = !contrast
        }
    }
}
