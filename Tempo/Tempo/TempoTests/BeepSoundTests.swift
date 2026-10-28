//
//  BeepSoundTests.swift
//  TempoTests
//

import AppKit
import Testing
@testable import Tempo

struct BeepSoundTests {
    @Test func wavHasValidHeaderAndPlayableData() {
        let data = BeepSound.wavData()
        #expect(String(decoding: data.prefix(4), as: UTF8.self) == "RIFF")
        #expect(String(decoding: data[8..<12], as: UTF8.self) == "WAVE")
        #expect(data.count > 44)
        #expect(NSSound(data: data) != nil)
    }

    @Test func patternIsAboutOneSecond() {
        let data = BeepSound.wavData()
        let seconds = Double(data.count - 44) / Double(BeepSound.sampleRate * 2)
        #expect(seconds > 0.6 && seconds < 1.2)
    }
}
