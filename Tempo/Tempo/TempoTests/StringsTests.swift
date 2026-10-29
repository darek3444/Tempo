//
//  StringsTests.swift
//  TempoTests
//

import Foundation
import Testing
@testable import Tempo

struct StringsTests {
    /// Pierwsza litera każdego wyrazu ma być wielka. Wyrazy zaczynające się od cyfry (`5m`) pomijamy,
    /// nawiasy i znaki na początku wyrazu ignorujemy (`(Min):`).
    private func wordsNotCapitalized(in text: String) -> [String] {
        text.split(separator: " ").compactMap { word in
            guard let first = word.drop(while: { !$0.isLetter && !$0.isNumber }).first else { return nil }
            guard first.isLetter else { return nil }
            return first.isUppercase ? nil : String(word)
        }
    }

    @Test func everyWordOfEveryStringStartsWithCapitalLetter() {
        for text in Strings.all {
            #expect(wordsNotCapitalized(in: text).isEmpty, "Napis \"\(text)\" ma wyraz od małej litery")
        }
    }

    @Test func checkerCatchesLowercaseWords() {
        #expect(wordsNotCapitalized(in: "show Floating window") == ["show", "window"])
        #expect(wordsNotCapitalized(in: "Timer Presets (Min):").isEmpty)
        #expect(wordsNotCapitalized(in: "Time's Up").isEmpty)
        #expect(wordsNotCapitalized(in: "5m 24m").isEmpty)
    }

    @Test func keyStringsHaveExpectedText() {
        #expect(Strings.start == "Start")
        #expect(Strings.menuShowFloatingWindow == "Show Floating Window")
        #expect(Strings.titlePlaceholder == "What Are You Working On?")
        #expect(Strings.all.count >= 20)
    }
}
