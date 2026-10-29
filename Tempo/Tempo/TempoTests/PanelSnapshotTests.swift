//
//  PanelSnapshotTests.swift
//  TempoTests
//
//  Renderuje panel do PNG, żeby dało się obejrzeć wygląd bez uruchamiania aplikacji.
//  Obrazy są załącznikami testu, wyciąga się je z wyniku (xcresult).
//

import SwiftUI
import Testing
@testable import Tempo

@MainActor
struct PanelSnapshotTests {
    private func render(_ name: String, engine: TimerEngine) throws {
        let view = ContentView(engine: engine)
            .padding(24)
            .background(Color(white: 0.22))
        let renderer = ImageRenderer(content: view)
        renderer.scale = 2
        guard let image = renderer.nsImage,
              let tiff = image.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let png = rep.representation(using: .png, properties: [:]) else {
            Issue.record("render failed for \(name)")
            return
        }
        Attachment.record(png, named: "\(name).png")
    }

    private func renderFloating(_ name: String, engine: TimerEngine, title: String? = nil) throws {
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "taskTitle")
        if let title { defaults.set(title, forKey: "taskTitle") }
        defer {
            if let saved { defaults.set(saved, forKey: "taskTitle") } else { defaults.removeObject(forKey: "taskTitle") }
        }
        let renderer = ImageRenderer(content: FloatingView(engine: engine).padding(24).background(Color(white: 0.5)))
        renderer.scale = 2
        guard let tiff = renderer.nsImage?.tiffRepresentation,
              let png = NSBitmapImageRep(data: tiff)?.representation(using: .png, properties: [:]) else {
            Issue.record("render failed for \(name)")
            return
        }
        Attachment.record(png, named: "\(name).png")
    }

    @Test func renderFloatingAtDifferentScales() throws {
        let defaults = UserDefaults.standard
        let saved = defaults.object(forKey: "floatingWindowScale")
        defer {
            if let saved { defaults.set(saved, forKey: "floatingWindowScale") } else { defaults.removeObject(forKey: "floatingWindowScale") }
        }
        let engine = TimerEngine()
        engine.select(minutes: 25)
        for scale in [0.6, 1.0, 2.0] {
            defaults.set(scale, forKey: "floatingWindowScale")
            try renderFloating("09-floating-scale-\(scale)", engine: engine, title: "pisanie raportu")
        }
    }

    @Test func renderStates() throws {
        let idle = TimerEngine()
        idle.select(minutes: 25)
        try render("01-idle", engine: idle)

        let running = TimerEngine()
        running.start(minutes: 25)
        try render("02-running", engine: running)

        let stopwatchIdle = TimerEngine()
        stopwatchIdle.setMode(.stopwatch)
        try render("03-stopwatch-idle", engine: stopwatchIdle)

        let stopwatchRunning = TimerEngine()
        stopwatchRunning.setMode(.stopwatch)
        stopwatchRunning.startStopwatch()
        try render("04-stopwatch-running", engine: stopwatchRunning)

        let defaults = UserDefaults.standard
        let savedTitle = defaults.object(forKey: "taskTitle")
        defaults.set("write the quarterly report", forKey: "taskTitle")
        let titled = TimerEngine()
        titled.start(minutes: 25)
        try render("05-with-title", engine: titled)
        try renderFloating("06-floating-title", engine: titled)
        try renderFloating("07-floating-long-title", engine: titled, title: "a very long task title that cannot possibly fit in one line")
        if let savedTitle {
            defaults.set(savedTitle, forKey: "taskTitle")
        } else {
            defaults.removeObject(forKey: "taskTitle")
        }
    }
}
