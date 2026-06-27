import SwiftUI

struct GameDefinition: Identifiable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let accent: Color
    let isAvailable: Bool

    @ViewBuilder
    var destination: some View {
        switch id {
        case "nebula-dodge":
            NebulaDodgeView()
        case "orbital-shooter":
            OrbitalShooterView()
        case "tic-tac-toe":
            TicTacToeView()
        case "nebula-signal":
            NebulaSignalView()
        case "gravity-flip":
            GravityFlipView()
        default:
            ComingSoonGameView(title: title)
        }
    }
}

enum GameCatalog {
    static let all: [GameDefinition] = [
        GameDefinition(
            id: "nebula-dodge",
            title: "Nebula Dodge",
            subtitle: "Dodge cosmic debris, chain combos",
            icon: "circle.circle.fill",
            accent: .cyan,
            isAvailable: true
        ),
        GameDefinition(
            id: "orbital-shooter",
            title: "Orbital Shooter",
            subtitle: "Move and blast waves straight up",
            icon: "scope",
            accent: .orange,
            isAvailable: true
        ),
        GameDefinition(
            id: "tic-tac-toe",
            title: "Cosmic Tic-Tac-Toe",
            subtitle: "Outsmart the nebula AI",
            icon: "grid",
            accent: .purple,
            isAvailable: true
        ),
        GameDefinition(
            id: "nebula-signal",
            title: "Nebula Signal",
            subtitle: "Watch the pattern, repeat the sequence",
            icon: "waveform.circle.fill",
            accent: .mint,
            isAvailable: true
        ),
        GameDefinition(
            id: "gravity-flip",
            title: "Gravity Flip",
            subtitle: "Hold to rise, release to fall",
            icon: "arrow.up.arrow.down.circle.fill",
            accent: .pink,
            isAvailable: true
        ),
    ]
}

struct ComingSoonGameView: View {
    let title: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hammer.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.title2.bold())
            Text("Coming soon")
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGroupedBackground))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}
