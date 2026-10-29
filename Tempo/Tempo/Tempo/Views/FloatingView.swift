//
//  FloatingView.swift
//  Tempo
//

import SwiftUI

struct FloatingView: View {
    let engine: TimerEngine

    @AppStorage("taskTitle") private var taskTitle = ""
    @AppStorage("floatingWindowScale") private var storedScale = 1.0

    var body: some View {
        let scale = FloatingMetrics.clamp(storedScale)
        let size = FloatingMetrics.size(scale: scale)
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 0) {
                if !taskTitle.isEmpty {
                    Text(taskTitle)
                        .font(.system(size: FloatingMetrics.titleFont(scale: scale), weight: .regular))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Text(engine.display(at: context.date))
                    .font(.system(size: FloatingMetrics.counterFont(scale: scale), weight: .light).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, FloatingMetrics.padding(scale: scale))
            .frame(width: size.width, height: size.height)
        }
    }
}
