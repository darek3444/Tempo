//
//  AppActionsTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

@MainActor
struct AppActionsTests {
    @Test func taskTitleIsClearedByReset() {
        let suite = UserDefaults(suiteName: "tempo.tests.title")!
        defer { suite.removePersistentDomain(forName: "tempo.tests.title") }

        suite.set("pisanie raportu", forKey: "taskTitle")
        AppActions.resetTaskTitle(suite)
        #expect(suite.string(forKey: "taskTitle") == "")
    }

    @Test func resetWorksWhenTitleWasNeverSet() {
        let suite = UserDefaults(suiteName: "tempo.tests.title2")!
        defer { suite.removePersistentDomain(forName: "tempo.tests.title2") }

        AppActions.resetTaskTitle(suite)
        #expect(suite.string(forKey: "taskTitle") == "")
    }
}
