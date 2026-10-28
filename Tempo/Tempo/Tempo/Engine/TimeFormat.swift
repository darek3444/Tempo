//
//  TimeFormat.swift
//  Tempo
//

import Foundation

enum TimeFormat {
    /// `24:59`, od godziny wzwyż `1:05:00`. Odliczanie zaokrągla sekundy w górę, stoper w dół.
    static func expanded(_ seconds: TimeInterval, countingUp: Bool = false) -> String {
        let value = max(seconds, 0)
        let total = Int(countingUp ? value.rounded(.down) : value.rounded(.up))
        let h = total / 3600
        let m = (total % 3600) / 60
        let s = total % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%d:%02d", m, s)
    }

    /// `24m`, od godziny wzwyż `3h 42m`. Odliczanie zaokrągla minuty w górę, stoper w dół.
    static func compact(_ seconds: TimeInterval, countingUp: Bool = false) -> String {
        let minutes = max(seconds, 0) / 60
        let totalMinutes = Int(countingUp ? minutes.rounded(.down) : minutes.rounded(.up))
        let h = totalMinutes / 60
        let m = totalMinutes % 60
        if h > 0 {
            return "\(h)h \(m)m"
        }
        return "\(m)m"
    }
}

extension TimerEngine {
    func display(at date: Date? = nil, compact: Bool = false) -> String {
        let seconds = displayedTime(at: date)
        let countingUp = mode == .stopwatch
        return compact
            ? TimeFormat.compact(seconds, countingUp: countingUp)
            : TimeFormat.expanded(seconds, countingUp: countingUp)
    }
}
