//
//  Pomodoro.swift
//  Tempo
//

import Foundation

enum TimerMode {
    case timer
    case pomodoro
}

enum PomodoroPhase {
    case focus
    case shortBreak
    case longBreak

    func label(cycle: Int, cycles: Int) -> String {
        switch self {
        case .focus: "focus \(cycle)/\(cycles)"
        case .shortBreak: "break \(cycle)/\(cycles)"
        case .longBreak: "long break \(cycle)/\(cycles)"
        }
    }
}

struct PomodoroConfig: Equatable {
    var focus: TimeInterval = 25 * 60
    var shortBreak: TimeInterval = 5 * 60
    var longBreak: TimeInterval = 15 * 60
    var cycles = 4

    init() {}

    init(focusMinutes: Int, shortBreakMinutes: Int, longBreakMinutes: Int, cycles: Int) {
        focus = TimeInterval(max(focusMinutes, 1) * 60)
        shortBreak = TimeInterval(max(shortBreakMinutes, 1) * 60)
        longBreak = TimeInterval(max(longBreakMinutes, 1) * 60)
        self.cycles = max(cycles, 1)
    }

    func duration(for phase: PomodoroPhase) -> TimeInterval {
        switch phase {
        case .focus: focus
        case .shortBreak: shortBreak
        case .longBreak: longBreak
        }
    }
}

enum TimerEvent: Equatable {
    case focusEnded
    case breakEnded
    case timerFinished

    var notificationTitle: String {
        switch self {
        case .focusEnded: "time for a break"
        case .breakEnded: "back to work"
        case .timerFinished: "time's up"
        }
    }
}
