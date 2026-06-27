import SwiftUI

struct OrbitalShooterBackground: View {
    let intensity: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var scrollSpeed: CGFloat {
        reduceMotion ? 0 : 90 + intensity * 180
    }

    var body: some View {
        TimelineView(.animation(minimumInterval: reduceMotion ? 60 : 1 / 30)) { timeline in
            let time = timeline.date.timeIntervalSinceReferenceDate
            let pulse = reduceMotion ? 0 : sin(time * 0.9) * 0.05

            Canvas { context, size in
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(hue: 0.92, saturation: 0.65, brightness: 0.07 + pulse),
                            Color(hue: 0.78, saturation: 0.55, brightness: 0.04),
                            Color(hue: 0.02, saturation: 0.4, brightness: 0.03)
                        ]),
                        startPoint: .zero,
                        endPoint: CGPoint(x: size.width, y: size.height)
                    )
                )

                drawNebulaClouds(context: &context, size: size, time: time)
                drawStarLayer(context: &context, size: size, time: time, layer: 0, count: 55, speedScale: 0.45, streak: false)
                drawStarLayer(context: &context, size: size, time: time, layer: 1, count: 40, speedScale: 0.75, streak: false)
                drawStarLayer(context: &context, size: size, time: time, layer: 2, count: 28, speedScale: 1.15, streak: true)

                if intensity > 0.7 {
                    drawSpeedLines(context: &context, size: size, time: time)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func drawNebulaClouds(context: inout GraphicsContext, size: CGSize, time: TimeInterval) {
        let drift = time * Double(scrollSpeed) * 0.08

        for index in 0..<4 {
            let seed = Double(index) * 2.17
            let baseX = size.width * (0.12 + 0.76 * CGFloat((sin(seed) + 1) / 2))
            var baseY = size.height * (0.08 + 0.84 * CGFloat((cos(seed * 1.3) + 1) / 2))
            baseY += CGFloat(drift + seed * 120).truncatingRemainder(dividingBy: size.height + 220) - 110

            let radius = 90 + CGFloat(sin(time * 0.35 + seed)) * 30 + intensity * 22
            let hue = 0.04 + Double(index) * 0.05

            context.drawLayer { layer in
                layer.addFilter(.blur(radius: 50))
                layer.fill(
                    Path(ellipseIn: CGRect(x: baseX - radius, y: baseY - radius, width: radius * 2, height: radius * 2)),
                    with: .color(Color(hue: hue, saturation: 0.85, brightness: 0.95).opacity(0.12 + Double(intensity) * 0.08))
                )
            }
        }
    }

    private func drawStarLayer(
        context: inout GraphicsContext,
        size: CGSize,
        time: TimeInterval,
        layer: Int,
        count: Int,
        speedScale: CGFloat,
        streak: Bool
    ) {
        for index in 0..<count {
            let seed = Double(index + layer * 137)
            let x = CGFloat((sin(seed * 3.1) + 1) / 2) * size.width
            let baseY = CGFloat((cos(seed * 2.7) + 1) / 2) * (size.height + 40)

            let offset = CGFloat(time) * scrollSpeed * speedScale
            var y = (baseY + offset + CGFloat(seed * 17)).truncatingRemainder(dividingBy: size.height + 40) - 20

            let twinkle = 0.45 + 0.55 * sin(time * 2.2 + seed)
            let alpha = twinkle * (0.35 + intensity * 0.55) * (streak ? 1.1 : 1)
            let starSize = CGFloat(0.8 + seed.truncatingRemainder(dividingBy: 2.2)) * (streak ? 1.4 : 1)

            if streak {
                let streakLength = starSize * (8 + speedScale * 10)
                var path = Path()
                path.move(to: CGPoint(x: x, y: y))
                path.addLine(to: CGPoint(x: x, y: y + streakLength))
                context.stroke(
                    path,
                    with: .color(.white.opacity(alpha * 0.75)),
                    style: StrokeStyle(lineWidth: starSize * 0.7, lineCap: .round)
                )
            } else {
                context.fill(
                    Path(ellipseIn: CGRect(x: x, y: y, width: starSize, height: starSize)),
                    with: .color(.white.opacity(alpha))
                )
            }
        }
    }

    private func drawSpeedLines(context: inout GraphicsContext, size: CGSize, time: TimeInterval) {
        for index in 0..<14 {
            let seed = Double(index) * 4.7
            let x = CGFloat((sin(seed * 1.9) + 1) / 2) * size.width
            let baseY = CGFloat(index) / 14 * (size.height + 80)
            let offset = CGFloat(time) * scrollSpeed * 1.35
            let y = (baseY + offset + CGFloat(seed * 11)).truncatingRemainder(dividingBy: size.height + 80) - 40
            let length = 28 + CGFloat(seed.truncatingRemainder(dividingBy: 18))

            var path = Path()
            path.move(to: CGPoint(x: x, y: y))
            path.addLine(to: CGPoint(x: x, y: y + length))

            context.stroke(
                path,
                with: .color(Color.orange.opacity(0.08 + Double(intensity) * 0.06)),
                style: StrokeStyle(lineWidth: 1.2, lineCap: .round)
            )
        }
    }
}
