//
//  Strings.swift
//  Tempo
//

/// Wszystkie napisy w interfejsie w jednym miejscu. Zasada: po angielsku, każdy wyraz od wielkiej litery
/// (jednostki typu `5m` i tytuł zadania wpisany przez użytkownika są poza tą regułą). Pilnuje jej test.
enum Strings {
    // Przyciski panelu
    static let start = "Start"
    static let pause = "Pause"
    static let resume = "Resume"
    static let cancel = "Cancel"
    static let restart = "Restart"
    static let titlePlaceholder = "What Are You Working On?"

    // Menu `...`
    static let menuTimer = "Timer"
    static let menuStopwatch = "Stopwatch"
    static let menuShowFloatingWindow = "Show Floating Window"
    static let menuSettings = "Settings..."
    static let menuQuit = "Quit"

    // Ustawienia
    static let timerPresets = "Timer Presets (Min):"
    static let alarmVolume = "Alarm Volume:"
    static let autoMute = "Automatically Mute After 5 Seconds"
    static let menuBarIcon = "Menu Bar Icon:"
    static let compact = "Compact"
    static let expanded = "Expanded"
    static let increaseContrast = "Increase Contrast"
    static let showFloatingWindow = "Show Floating Window"
    static let launchAtLogin = "Launch At Login"
    static let floatingWindowSize = "Floating Window Size:"
    static let alarmSound = "Alarm Sound:"
    static let soundBeep = "Beep"
    static let soundTink = "Tink"
    static let soundGlass = "Glass"
    static let soundHero = "Hero"

    // Pełny ekran
    static let menuFullScreen = "Full Screen"
    static let exitFullScreen = "Exit Full Screen"
    static let themeOnyx = "Onyx"
    static let themeGold = "Gold"
    static let themeMidnight = "Midnight"
    static let fullscreenHint = "Space: Pause Or Resume  ·  Esc: Exit"

    static let all: [String] = [
        start, pause, resume, cancel, restart, titlePlaceholder,
        menuTimer, menuStopwatch, menuShowFloatingWindow, menuSettings, menuQuit,
        timerPresets, alarmVolume, autoMute, menuBarIcon, compact, expanded,
        increaseContrast, showFloatingWindow, launchAtLogin, floatingWindowSize,
        alarmSound, soundBeep, soundTink, soundGlass, soundHero,
        menuFullScreen, exitFullScreen, themeOnyx, themeGold, themeMidnight, fullscreenHint,
        TimerEvent.timerFinished.notificationTitle,
    ]
}
