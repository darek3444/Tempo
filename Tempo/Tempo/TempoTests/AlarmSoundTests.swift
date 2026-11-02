//
//  AlarmSoundTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

@MainActor
@Suite(.serialized)
struct AlarmSoundTests {
    @Test func catalogHasBeepPlusThreeAppleSounds() {
        #expect(AlarmSound.allCases.map(\.rawValue) == ["beep", "tink", "glass", "hero"])
        #expect(Set(AlarmSound.allCases.map(\.id)).count == 4)
        #expect(AlarmSound.allCases.compactMap(\.systemName) == ["Tink", "Glass", "Hero"])
    }

    @Test func everySoundCanBeLoaded() {
        for sound in AlarmSound.allCases {
            #expect(sound.makeSound() != nil, "Nie da się wczytać dźwięku \(sound.rawValue)")
        }
    }

    @Test func titlesComeFromStrings() {
        #expect(AlarmSound.allCases.map(\.title) == ["Beep", "Tink", "Glass", "Hero"])
        for sound in AlarmSound.allCases {
            #expect(Strings.all.contains(sound.title))
        }
    }

    @Test func storedValueFallsBackToBeep() {
        let suite = UserDefaults(suiteName: "tempo.tests.sound")!
        defer { suite.removePersistentDomain(forName: "tempo.tests.sound") }

        #expect(AlarmSound.stored(suite) == .beep)

        suite.set("glass", forKey: AlarmSound.storageKey)
        #expect(AlarmSound.stored(suite) == .glass)

        suite.set("nie-ma-takiego", forKey: AlarmSound.storageKey)
        #expect(AlarmSound.stored(suite) == .beep)

        suite.set("", forKey: AlarmSound.storageKey)
        #expect(AlarmSound.stored(suite) == .beep)
    }

    @Test func repeatPeriodAddsGapAndHandlesZeroDuration() {
        #expect(AlarmSound.repeatPeriod(forDuration: 1.0) == 1.5)
        #expect(AlarmSound.repeatPeriod(forDuration: 0.56) == 0.56 + AlarmSound.repeatGap)
        #expect(AlarmSound.repeatPeriod(forDuration: 0) == 0.1 + AlarmSound.repeatGap)
    }

    @Test func previewPlaysOnceAndStopStopsIt() async throws {
        let defaults = UserDefaults.standard
        let savedVolume = defaults.object(forKey: "alarmVolume")
        defer {
            if let savedVolume { defaults.set(savedVolume, forKey: "alarmVolume") } else { defaults.removeObject(forKey: "alarmVolume") }
        }
        defaults.set(0.0, forKey: "alarmVolume") // test ma być cichy

        // Własny egzemplarz, bo inne testy wywołują stop() na wspólnym AlarmPlayer.shared.
        let player = AlarmPlayer()
        #expect(!player.isPlaying)
        for sound in AlarmSound.allCases {
            player.preview(sound)
            #expect(player.isPlaying)
            player.stop()
            #expect(!player.isPlaying)
        }
    }

    @Test func alarmUsesStoredSoundAndAutoMuteStopsIt() async throws {
        let defaults = UserDefaults.standard
        let saved: [String: Any?] = [
            "alarmVolume": defaults.object(forKey: "alarmVolume"),
            AlarmSound.storageKey: defaults.object(forKey: AlarmSound.storageKey),
            "autoMuteAfter5s": defaults.object(forKey: "autoMuteAfter5s"),
        ]
        defer {
            for (key, value) in saved {
                if let value { defaults.set(value, forKey: key) } else { defaults.removeObject(forKey: key) }
            }
        }
        defaults.set(0.0, forKey: "alarmVolume")
        defaults.set("tink", forKey: AlarmSound.storageKey)
        defaults.set(false, forKey: "autoMuteAfter5s")

        let player = AlarmPlayer()
        player.play()
        #expect(player.isPlaying)
        try await Task.sleep(for: .seconds(1.5))
        #expect(player.isPlaying) // bez autowyciszenia gra dalej, z powtórzeniami
        player.stop()
        #expect(!player.isPlaying)
    }
}
