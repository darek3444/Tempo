//
//  FullscreenTheme.swift
//  Tempo
//

import Foundation
import SwiftUI

/// Style kolorów pełnego ekranu. Wszystkie ciemne (tryb jasny jest poza zakresem aplikacji).
enum FullscreenTheme: String, CaseIterable, Identifiable {
    case onyx
    case gold
    case midnight

    static let storageKey = "fullscreenTheme"

    var id: String { rawValue }

    var title: String {
        switch self {
        case .onyx: Strings.themeOnyx
        case .gold: Strings.themeGold
        case .midnight: Strings.themeMidnight
        }
    }

    var backgroundHex: UInt32 {
        switch self {
        case .onyx: 0x000000
        case .gold: 0x14130F
        case .midnight: 0x0B1426
        }
    }

    var digitsHex: UInt32 {
        switch self {
        case .onyx: 0xFFFFFF
        case .gold: 0xF2CE6B
        case .midnight: 0xE6F0FF
        }
    }

    var secondaryHex: UInt32 {
        switch self {
        case .onyx: 0x999999
        case .gold: 0xA8A292
        case .midnight: 0x8FA3C2
        }
    }

    var background: Color { Color(hex: backgroundHex) }
    var digits: Color { Color(hex: digitsHex) }
    var secondary: Color { Color(hex: secondaryHex) }

    /// Zapisany styl. Brak lub nieznana wartość daje Onyx.
    static func stored(_ defaults: UserDefaults = .standard) -> FullscreenTheme {
        FullscreenTheme(rawValue: defaults.string(forKey: storageKey) ?? "") ?? .onyx
    }

    /// Kontrast dwóch kolorów według WCAG (od 1 do 21).
    static func contrast(_ first: UInt32, _ second: UInt32) -> Double {
        func channel(_ value: UInt32) -> Double {
            let c = Double(value) / 255
            return c <= 0.03928 ? c / 12.92 : pow((c + 0.055) / 1.055, 2.4)
        }
        func luminance(_ hex: UInt32) -> Double {
            0.2126 * channel((hex >> 16) & 0xFF) + 0.7152 * channel((hex >> 8) & 0xFF) + 0.0722 * channel(hex & 0xFF)
        }
        let a = luminance(first), b = luminance(second)
        return (max(a, b) + 0.05) / (min(a, b) + 0.05)
    }
}
