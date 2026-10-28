//
//  TimeFormat.swift
//  Tempo
//

import Foundation

enum TimeFormat {
    /// `24:59`, od godziny wzwyż `1:05:00`. Sekundy zaokrąglane w górę.
    static func expanded(_ seconds: TimeInterval) -> String {
        let total = Int(max(seconds, 0).rounded(.up))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    /// `24m`, od godziny wzwyż `3h 42m`. Minuty zaokrąglane w górę.
    static func compact(_ seconds: TimeInterval) -> String {
        let totalMinutes = Int((max(seconds, 0) / 60).rounded(.up))
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h > 0 {
            return "\(h)h \(m)m"
        }
        return "\(m)m"
    }
}
