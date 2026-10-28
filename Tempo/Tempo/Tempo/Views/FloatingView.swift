//
//  FloatingView.swift
//  Tempo
//

import SwiftUI

struct FloatingView: View {
    static let size = CGSize(width: 200, height: 88)

    let engine: TimerEngine

    @AppStorage("taskTitle") private var taskTitle = ""

    var body: some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            VStack(spacing: 2) {
                if !taskTitle.isEmpty {
                    Text(taskTitle)
                        .font(.system(size: 13, weight: .regular))
                        .foregroundStyle(Theme.textSecondary)
                        .lineLimit(1)
                        .truncationMode(.tail)
                }
                Text(TimeFormat.expanded(engine.remaining(at: context.date)))
                    .font(.system(size: 44, weight: .light).monospacedDigit())
                    .foregroundStyle(.white)
            }
            .padding(.horizontal, 16)
            .frame(width: Self.size.width, height: Self.size.height)
            .background(Color.black, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        }
    }
}
