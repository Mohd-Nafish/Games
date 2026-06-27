import SwiftUI

struct OrbitalShooterParticleView: View {
    let particles: [ShooterParticle]
    let shockRings: [ShockRing]

    var body: some View {
        Canvas { context, _ in
            for ring in shockRings {
                var path = Path()
                path.addEllipse(in: CGRect(
                    x: ring.x - ring.radius,
                    y: ring.y - ring.radius,
                    width: ring.radius * 2,
                    height: ring.radius * 2
                ))
                context.stroke(
                    path,
                    with: .color(Color(hue: ring.hue, saturation: 0.9, brightness: 1).opacity(ring.opacity)),
                    lineWidth: 3
                )
            }

            for particle in particles {
                let alpha = max(0, particle.life)
                let rect = CGRect(
                    x: particle.x - particle.size / 2,
                    y: particle.y - particle.size / 2,
                    width: particle.size,
                    height: particle.size
                )
                context.fill(
                    Path(ellipseIn: rect),
                    with: .color(Color(hue: particle.hue, saturation: 0.85, brightness: 1).opacity(alpha))
                )
            }
        }
        .allowsHitTesting(false)
    }
}
