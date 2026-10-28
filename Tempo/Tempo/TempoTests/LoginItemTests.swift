//
//  LoginItemTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

struct LoginItemTests {
    @Test func onlyApplicationsFolderCountsAsInstalled() {
        #expect(LoginItem.isInstalledCopy(bundlePath: "/Applications/Tempo.app"))
        #expect(!LoginItem.isInstalledCopy(bundlePath: "/Users/x/Library/Developer/Xcode/DerivedData/Tempo-abc/Build/Products/Debug/Tempo.app"))
        #expect(!LoginItem.isInstalledCopy(bundlePath: "/Users/x/Applications/Tempo.app"))
    }

    @Test func testHostIsNotTreatedAsInstalledCopy() {
        // Testy działają w kopii Debug z DerivedData, więc nie wolno jej dotykać wpisu w systemie.
        #expect(!LoginItem.isInstalledCopy())
    }

    @Test func nonInstalledCopyReadsStoredValueAndIgnoresSet() {
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "launchAtLogin")
        defer {
            if let saved { defaults.set(saved, forKey: "launchAtLogin") } else { defaults.removeObject(forKey: "launchAtLogin") }
        }
        defaults.set(true, forKey: "launchAtLogin")
        #expect(LoginItem.isEnabled == true)
        LoginItem.set(false)
        #expect(LoginItem.isEnabled == true)
    }
}
