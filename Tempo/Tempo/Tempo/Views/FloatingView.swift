//
//  FloatingView.swift
//  Tempo
//

import SwiftUI

struct FloatingView: View {
    static let size = CGSize(width: 150, height: 62)

    let engine: TimerEngine

    @AppStorage("taskTitle") private var taskTitle = ""

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 0) {
                if !taskTitle.isEmpty {
                    Text(taskTitle)
                        .font(.system(size: 11, weight: .regular))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Text(engine.display(at: context.date))
                    .font(.system(size: 32, weight: .light).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 12)
            .frame(width: Self.size.width, height: Self.size.height)
        }
    }
}
