import SwiftUI

struct EnemyView: View {
    let enemy: Enemy

    var body: some View {
        ZStack {
            glow

            Group {
                switch enemy.kind {
                case .shard:
                    shard
                case .comet:
                    comet
                case .pulsar:
                    pulsar
                }
            }
            .rotationEffect(.degrees(enemy.rotation))
            .scaleEffect(enemy.scale)
        }
    }

    private var glow: some View {
        Circle()
            .fill(Color(hue: enemy.hue, saturation: 0.9, brightness: 1).opacity(0.25))
            .frame(width: 70, height: 70)
            .blur(radius: 12)
    }

    private var shard: some View {
        ShardShape()
            .fill(
                LinearGradient(
                    colors: [
                        Color(hue: enemy.hue, saturation: 0.9, brightness: 1),
                        Color(hue: enemy.hue + 0.08, saturation: 0.8, brightness: 0.5)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .frame(width: 36, height: 44)
            .shadow(color: Color(hue: enemy.hue, saturation: 1, brightness: 0.8).opacity(0.8), radius: 8)
    }

    private var comet: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [.clear, Color(hue: enemy.hue, saturation: 0.8, brightness: 0.9).opacity(0.7)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(width: 10, height: 50)
                .offset(y: -20)

            Circle()
                .fill(Color(hue: enemy.hue, saturation: 0.95, brightness: 1))
                .frame(width: 26, height: 26)
        }
    }

    private var pulsar: some View {
        ZStack {
            ForEach(0..<3, id: \.self) { ring in
                Circle()
                    .stroke(Color(hue: enemy.hue, saturation: 0.9, brightness: 1).opacity(0.35 - Double(ring) * 0.1), lineWidth: 2)
                    .frame(width: 36 + CGFloat(ring) * 14, height: 36 + CGFloat(ring) * 14)
            }

            Circle()
                .fill(Color(hue: enemy.hue, saturation: 1, brightness: 1))
                .frame(width: 22, height: 22)
        }
    }
}

private struct ShardShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let w = rect.width
        let h = rect.height
        path.move(to: CGPoint(x: w * 0.5, y: 0))
        path.addLine(to: CGPoint(x: w, y: h * 0.35))
        path.addLine(to: CGPoint(x: w * 0.72, y: h))
        path.addLine(to: CGPoint(x: w * 0.28, y: h))
        path.addLine(to: CGPoint(x: 0, y: h * 0.35))
        path.closeSubpath()
        return path
    }
}
