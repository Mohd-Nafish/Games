import SwiftUI

enum NebulaSignalPhase {
    case menu
    case showingSequence
    case playerInput
    case gameOver
}

struct SignalOrbStyle: Identifiable {
    let id: Int
    let hue: Double
    let name: String

    static let all: [SignalOrbStyle] = [
        SignalOrbStyle(id: 0, hue: 0.52, name: "Cyan"),
        SignalOrbStyle(id: 1, hue: 0.88, name: "Magenta"),
        SignalOrbStyle(id: 2, hue: 0.08, name: "Solar"),
        SignalOrbStyle(id: 3, hue: 0.35, name: "Aurora")
    ]
}

struct SignalParticle: Identifiable {
    let id = UUID()
    var orbIndex: Int
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var life: CGFloat
    var size: CGFloat
    var hue: Double
}

enum SignalOrbLayout {
    static func centers(in size: CGSize) -> [CGPoint] {
        let padding: CGFloat = 24
        let spacing: CGFloat = 20
        let cellW = (size.width - padding * 2 - spacing) / 2
        let cellH = cellW

        return (0..<4).map { index in
            let col = CGFloat(index % 2)
            let row = CGFloat(index / 2)
            let x = padding + col * (cellW + spacing) + cellW / 2
            let y = padding + row * (cellH + spacing) + cellH / 2
            return CGPoint(x: x, y: y)
        }
    }
}
