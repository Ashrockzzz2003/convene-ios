//
//  PulsingDottedLogo.swift
//  convene
//
//  A ring of dots with a travelling shimmer wrapped around a centered glyph —
//  reminiscent of the Apple Account sign-in mark.
//

import SwiftUI

struct PulsingDottedLogo: View {
    var symbol: String = "point.topleft.down.to.point.bottomright.curvepath"
    var diameter: CGFloat = 116
    var tint: Color = .conveneAccent

    private let dotCount = 24
    /// How many full revolutions the shimmer makes per second.
    private let cyclesPerSecond = 0.4

    var body: some View {
        TimelineView(.animation) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let phase = (time * cyclesPerSecond).truncatingRemainder(dividingBy: 1)

            ZStack {
                ForEach(0..<dotCount, id: \.self) { index in
                    let fraction = Double(index) / Double(dotCount)
                    let intensity = pow(1 - wrappedDistance(fraction, phase), 6)

                    Circle()
                        .fill(tint)
                        .frame(width: dotSize, height: dotSize)
                        .scaleEffect(0.75 + 0.6 * intensity)
                        .opacity(0.25 + 0.75 * intensity)
                        .offset(y: -ringRadius)
                        .rotationEffect(.degrees(fraction * 360))
                }

                Image(systemName: symbol)
                    .font(.system(size: diameter * 0.3, weight: .bold))
                    .foregroundStyle(tint)
            }
            .frame(width: diameter, height: diameter)
        }
        .frame(width: diameter, height: diameter)
        .accessibilityHidden(true)
    }

    private var dotSize: CGFloat { diameter * 0.075 }
    private var ringRadius: CGFloat { diameter / 2 - dotSize / 2 - 1 }

    /// Shortest normalized distance between two points on a [0, 1) loop, scaled to 0...1.
    private func wrappedDistance(_ a: Double, _ b: Double) -> Double {
        let raw = abs(a - b)
        return min(raw, 1 - raw) * 2
    }
}

#Preview {
    PulsingDottedLogo()
        .padding()
}
