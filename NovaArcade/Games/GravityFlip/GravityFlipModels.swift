import SwiftUI

enum GravityFlipPhase {
    case menu
    case playing
    case gameOver
}

struct GravityBarrier: Identifiable {
    let id = UUID()
    var x: CGFloat
    var gapCenterY: CGFloat
    var gapHeight: CGFloat
    let width: CGFloat
    var scored = false
}

struct GravityParticle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: CGFloat
    var size: CGFloat
    var hue: Double
}

struct GravityFlipPulse: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat
    var life: CGFloat
}
