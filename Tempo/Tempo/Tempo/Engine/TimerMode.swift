//
//  TimerMode.swift
//  Tempo
//

import Foundation

enum TimerMode {
    case timer
    case stopwatch
}

enum TimerEvent: Equatable {
    case timerFinished

    var notificationTitle: String {
        switch self {
        case .timerFinished: "time's up"
        }
    }
}
