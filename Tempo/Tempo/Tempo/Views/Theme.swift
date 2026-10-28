//
//  Theme.swift
//  Tempo
//

import SwiftUI

enum Theme {
    static let panel = Color(hex: 0x2A2A2C)
    static let tick = Color.white.opacity(0.25)
    static let accent = Color(hex: 0xFF453A)
}

extension Color {
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
