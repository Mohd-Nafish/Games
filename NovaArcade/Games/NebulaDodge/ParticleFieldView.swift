import SwiftUI

struct ParticleFieldView: View {
    let particles: [Particle]
    let shockwaves: [Shockwave]
    let floatingTexts: [FloatingText]

    var body: some View {
        Canvas { context, size in
            for wave in shockwaves {
                var path = Path()
                path.addEllipse(in: CGRect(
                    x: wave.x - wave.radius,
                    y: wave.y - wave.radius,
                    width: wave.radius * 2,
                    height: wave.radius * 2
                ))
                context.stroke(
                    path,
                    with: .color(Color(hue: wave.hue, saturation: 0.9, brightness: 1).opacity(wave.opacity)),
                    lineWidth: 3
                )
            }

            for particle in particles {
                let alpha = max(0, particle.life)
                let rect = CGRect(
                    x: particle.x - particle.size,
                    y: particle.y - particle.size,
                    width: particle.size * 2,
                    height: particle.size * 2
                )
                let color = Color(hue: particle.hue, saturation: 0.85, brightness: 1).opacity(Double(alpha))

                if particle.glow {
                    context.drawLayer { layer in
                        layer.addFilter(.blur(radius: particle.size * 0.8))
                        layer.fill(Path(ellipseIn: rect), with: .color(color.opacity(Double(alpha) * 0.7)))
                    }
                }
                context.fill(Path(ellipseIn: rect), with: .color(color))
            }

            for text in floatingTexts {
                let alpha = max(0, text.life)
                context.draw(
                    Text(text.text)
                        .font(.system(size: 18, weight: .black, design: .rounded))
                        .foregroundStyle(Color(hue: text.hue, saturation: 0.9, brightness: 1)),
                    at: CGPoint(x: text.x, y: text.y),
                    anchor: .center
                )
            }
        }
        .allowsHitTesting(false)
    }
}
