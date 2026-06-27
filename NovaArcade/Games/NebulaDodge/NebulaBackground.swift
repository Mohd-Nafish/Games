import SwiftUI

struct NebulaBackground: View {
    let intensity: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 60 : 1 / 30)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let drift = reduceMotion ? 0 : time * 0.12
            let pulse = reduceMotion ? 0 : sin(time * 0.8) * 0.06

            Canvas { context, size in
                let rect = CGRect(origin: .zero, size: size)

                context.fill(
                    Path(rect),
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(hue: 0.72, saturation: 0.7, brightness: 0.08 + pulse),
                            Color(hue: 0.58, saturation: 0.65, brightness: 0.05),
                            Color(hue: 0.82, saturation: 0.55, brightness: 0.03)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: size.height)
                    )
                )

                for star in starField(size: size, time: time) {
                    let alpha = star.brightness * (0.5 + intensity * 0.5)
                    context.fill(
                        Path(ellipseIn: CGRect(x: star.x, y: star.y, width: star.size, height: star.size)),
                        with: .color(.white.opacity(alpha))
                    )
                }

                let blobCount = 4
                for index in 0..<blobCount {
                    let phase = Double(index) * 1.7 + drift
                    let cx = size.width * (0.2 + 0.6 * CGFloat((sin(phase * 0.4) + 1) / 2))
                    let cy = size.height * (0.15 + 0.7 * CGFloat((cos(phase * 0.33 + 1) + 1) / 2))
                    let radius = 120 + CGFloat(sin(phase)) * 40 + intensity * 30
                    let hue = 0.55 + Double(index) * 0.08 + pulse

                    context.drawLayer { layer in
                        layer.addFilter(.blur(radius: 50))
                        layer.fill(
                            Path(ellipseIn: CGRect(x: cx - radius, y: cy - radius, width: radius * 2, height: radius * 2)),
                            with: .color(Color(hue: hue, saturation: 0.8, brightness: 0.9).opacity(0.18 + Double(intensity) * 0.1))
                        )
                    }
                }
            }
        }
        .ignoresSafeArea()
    }

    private struct Star {
        let x: CGFloat
        let y: CGFloat
        let size: CGFloat
        let brightness: Double
    }

    private func starField(size: CGSize, time: TimeInterval) -> [Star] {
        (0..<80).map { index in
            let seed = Double(index) * 97.13
            let x = CGFloat((sin(seed) + 1) / 2) * size.width
            let y = CGFloat((cos(seed * 1.3) + 1) / 2) * size.height
            let twinkle = (sin(time * 2 + seed) + 1) / 2
            return Star(
                x: x,
                y: y,
                size: CGFloat(1 + (seed.truncatingRemainder(dividingBy: 2.5))),
                brightness: 0.15 + twinkle * 0.35
            )
        }
    }
}
