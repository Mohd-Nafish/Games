import SwiftUI

struct Enemy: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var rotation: Double
    var spin: Double
    var speed: CGFloat
    var hue: Double
    var scale: CGFloat
    var kind: Kind

    enum Kind: CaseIterable {
        case shard
        case comet
        case pulsar
    }
}

struct Particle: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: CGFloat
    var maxLife: CGFloat
    var size: CGFloat
    var hue: Double
    var glow: Bool
}

struct Shockwave: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var radius: CGFloat
    var opacity: Double
    var hue: Double
}

struct FloatingText: Identifiable {
    let id = UUID()
    var x: CGFloat
    var y: CGFloat
    var text: String
    var life: CGFloat
    var hue: Double
}

enum GamePhase {
    case menu
    case playing
    case gameOver
}
