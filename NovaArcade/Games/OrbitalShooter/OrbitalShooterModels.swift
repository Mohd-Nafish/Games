import SwiftUI

enum OrbitalShooterPhase {
    case menu
    case playing
    case gameOver
}

struct ShooterBullet: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
}

struct ShooterEnemy: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var hue: Double
    var wobblePhase: Double
}

struct ShooterParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: CGFloat
    var size: CGFloat
    var hue: Double
}

struct ShockRing: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat
    var opacity: Double
    var hue: Double
}
