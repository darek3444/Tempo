import AppKit
import Testing
@testable import Tempo

@MainActor
struct WindowDiscoveryTests {
    @Test func openPanelProgrammatically() async throws {
        try await Task.sleep(for: .seconds(2))
        StatusItemOpener.openPanel()
        var samples: [String] = []
        for i in 0..<6 {
            try await Task.sleep(for: .milliseconds(500))
            let panel = NSApp.windows.first { NSStringFromClass(type(of: $0)).contains("MenuBarExtraWindow") }
            samples.append("t=\(i) visible=\(panel?.isVisible ?? false) alpha=\(panel?.alphaValue ?? -1) key=\(panel?.isKeyWindow ?? false) frame=\(String(describing: panel?.frame)) active=\(NSApp.isActive) shown=\(StatusItemOpener.isPanelVisible)")
        }
        Attachment.record(samples.joined(separator: "\n"), named: "open.txt")
    }
}
