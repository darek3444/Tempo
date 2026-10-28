//
//  NotchedSlider.swift
//  Tempo
//

import SwiftUI

struct NotchedSlider: View {
    let fraction: Double
    let markerColor: Color
    let isInteractive: Bool
    let tickCount: Int
    var onChange: (Double) -> Void = { _ in }

    var body: some View {
        GeometryReader { geo in
            let width = geo.size.width
            ZStack(alignment: .leading) {
                Canvas { context, size in
                    for i in 0...tickCount {
                        let x = size.width * CGFloat(i) / CGFloat(tickCount)
                        var path = Path()
                        path.move(to: CGPoint(x: x, y: 3))
                        path.addLine(to: CGPoint(x: x, y: size.height - 3))
                        context.stroke(path, with: .color(Theme.tick), lineWidth: 1)
                    }
                }
                Rectangle()
                    .fill(markerColor)
                    .frame(width: 2, height: geo.size.height)
                    .offset(x: width * min(max(fraction, 0), 1) - 1)
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0).onChanged { value in
                    guard isInteractive else { return }
                    onChange(min(max(value.location.x / width, 0), 1))
                }
            )
        }
        .frame(height: 26)
    }
}
