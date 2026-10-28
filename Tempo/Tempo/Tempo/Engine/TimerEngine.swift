//
//  TimerEngine.swift
//  Tempo
//

import Foundation
import Observation

@Observable
final class TimerEngine {
    private(set) var state: TimerState = .idle
    private(set) var duration: TimeInterval = 0
    private(set) var endDate: Date?
    private(set) var remainingWhenPaused: TimeInterval?

    @ObservationIgnored private let now: () -> Date

    init(now: @escaping () -> Date = Date.init) {
        self.now = now
    }

    func select(minutes: Double) {
        guard state == .idle || state == .finished else { return }
        duration = max(minutes, 0) * 60
        endDate = nil
        remainingWhenPaused = nil
        state = .idle
    }

    func start(minutes: Double) {
        duration = minutes * 60
        endDate = now().addingTimeInterval(duration)
        remainingWhenPaused = nil
        state = .running
    }

    func pause() {
        guard state == .running else { return }
        remainingWhenPaused = remaining()
        endDate = nil
        state = .paused
    }

    func resume() {
        guard state == .paused, let left = remainingWhenPaused else { return }
        endDate = now().addingTimeInterval(left)
        remainingWhenPaused = nil
        state = .running
    }

    func cancel() {
        endDate = nil
        remainingWhenPaused = nil
        state = .idle
    }

    func restart() {
        guard state != .idle else { return }
        start(minutes: duration / 60)
    }

    func remaining(at date: Date? = nil) -> TimeInterval {
        switch state {
        case .idle:
            return duration
        case .paused:
            return remainingWhenPaused ?? 0
        case .finished:
            return 0
        case .running:
            guard let endDate else { return 0 }
            let left = endDate.timeIntervalSince(date ?? now())
            return min(max(left, 0), duration)
        }
    }

    func refresh() {
        guard state == .running, remaining() <= 0 else { return }
        state = .finished
    }
}
