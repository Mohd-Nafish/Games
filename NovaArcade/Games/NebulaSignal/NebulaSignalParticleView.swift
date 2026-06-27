import SwiftUI

struct NebulaSignalParticleView: View {
    let particles: [SignalParticle]
    let centers: [CGPoint]

    var body: some View {
        Canvas { context, _ in
            for particle in particles {
                guard centers.indices.contains(particle.orbIndex) else { continue }
                let origin = centers[particle.orbIndex]
                let alpha = max(0, particle.life)
                let x = origin.x + particle.x
                let y = origin.y + particle.y
                let rect = CGRect(
                    x: x - particle.size / 2,
                    y: y - particle.size / 2,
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
