//
//  AlarmSound.swift
//  Tempo
//

import AppKit

/// Dźwięki alarmu do wyboru: nasze generowane pikanie i trzy dźwięki z biblioteki Apple
/// (`/System/Library/Sounds`), bez dołączania plików audio.
enum AlarmSound: String, CaseIterable, Identifiable {
    case beep
    case tink
    case glass
    case hero

    static let storageKey = "alarmSound"
    /// Przerwa między kolejnymi odtworzeniami krótkich dźwięków Apple.
    static let repeatGap: TimeInterval = 0.5

    var id: String { rawValue }

    var title: String {
        switch self {
        case .beep: Strings.soundBeep
        case .tink: Strings.soundTink
        case .glass: Strings.soundGlass
        case .hero: Strings.soundHero
        }
    }

    /// Nazwa dźwięku systemowego, `nil` dla generowanego pikania.
    var systemName: String? {
        switch self {
        case .beep: nil
        case .tink: "Tink"
        case .glass: "Glass"
        case .hero: "Hero"
        }
    }

    /// Zapisany wybór. Brak lub nieznana wartość daje pikanie.
    static func stored(_ defaults: UserDefaults = .standard) -> AlarmSound {
        AlarmSound(rawValue: defaults.string(forKey: storageKey) ?? "") ?? .beep
    }

    func makeSound() -> NSSound? {
        if let systemName { return NSSound(named: systemName) }
        return NSSound(data: BeepSound.wavData())
    }

    /// Co ile sekund powtarzać dźwięk Apple, żeby grał z przerwą. Pikanie ma ciszę w samym pliku i gra w pętli.
    static func repeatPeriod(forDuration duration: TimeInterval) -> TimeInterval {
        max(duration, 0.1) + repeatGap
    }
}
