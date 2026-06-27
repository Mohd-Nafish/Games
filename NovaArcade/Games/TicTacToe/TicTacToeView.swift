import SwiftUI

struct TicTacToeView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var engine = TicTacToeEngine()
    @State private var showQuitAlert = false

    var body: some View {
        ZStack {
            NebulaBackground(intensity: engine.phase == .playing ? 0.85 : 0.5)
                .ignoresSafeArea()

            VStack(spacing: 20) {
                if engine.phase != .menu {
                    header
                        .padding(.horizontal, 24)
                        .padding(.top, 8)
                }

                Spacer()

                if engine.phase != .menu {
                    TicTacToeBoardView(
                        board: engine.board,
                        winningLine: engine.winningLine,
                        lastPlacedIndex: engine.lastPlacedIndex,
                        isInteractive: engine.phase == .playing && !engine.isCPUMoving
                    ) { index in
                        engine.tapCell(at: index)
                    }
                    .padding(.horizontal, 28)
                    .id(engine.roundID)
                }

                Spacer()
            }

            if engine.phase == .menu {
                TicTacToeMenuView(
                    wins: engine.wins,
                    losses: engine.losses,
                    draws: engine.draws
                ) { mode in
                    engine.startRound(mode: mode)
                }
            }

            if engine.phase == .finished {
                TicTacToeResultView(
                    outcome: engine.outcome,
                    gameMode: engine.gameMode,
                    onRematch: {
                        SoundManager.shared.playRetry()
                        engine.startRound(mode: engine.gameMode)
                    },
                    onMenu: {
                        SoundManager.shared.playMenuReturn()
                        engine.returnToMenu()
                    }
                )
            }

            if engine.isCPUMoving {
                VStack {
                    Spacer()
                    Text("Opponent thinking...")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.55))
                        .padding(.bottom, 36)
                }
                .allowsHitTesting(false)
            }
        }
        .preferredColorScheme(.dark)
        .gameQuitToolbar(
            isVisible: true,
            requiresConfirmation: engine.phase != .menu,
            showQuitAlert: $showQuitAlert,
            onQuit: quitToArcade
        )
    }

    private func quitToArcade() {
        SoundManager.shared.stopAmbient()
        if engine.phase != .menu {
            engine.returnToMenu()
        }
        dismiss()
    }

    @ViewBuilder
    private var header: some View {
        switch engine.gameMode {
        case .vsComputer:
            computerHeader
        case .twoPlayer:
            twoPlayerHeader
        }
    }

    private var computerHeader: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text("YOU")
                    .font(.caption2.bold())
                    .foregroundStyle(.cyan.opacity(0.8))
                Text("X")
                    .font(.title.bold())
                    .foregroundStyle(.cyan)
            }

            Spacer()

            VStack(spacing: 2) {
                Text("RECORD")
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.45))
                Text("\(engine.wins)-\(engine.losses)-\(engine.draws)")
                    .font(.subheadline.bold())
                    .foregroundStyle(.white.opacity(0.8))
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 4) {
                Text("CPU")
                    .font(.caption2.bold())
                    .foregroundStyle(.pink.opacity(0.8))
                Text("O")
                    .font(.title.bold())
                    .foregroundStyle(.pink)
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private var twoPlayerHeader: some View {
        VStack(spacing: 10) {
            HStack {
                playerBadge(title: "PLAYER 1", mark: "X", color: .cyan, isActive: engine.currentTurn == .x)
                Spacer()
                playerBadge(title: "PLAYER 2", mark: "O", color: .pink, isActive: engine.currentTurn == .o)
            }

            if engine.phase == .playing, engine.outcome == .ongoing {
                Text(engine.currentTurn == .x ? "Player 1's turn" : "Player 2's turn")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.6))
            }
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 14)
        .background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
    }

    private func playerBadge(title: String, mark: String, color: Color, isActive: Bool) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption2.bold())
                .foregroundStyle(color.opacity(isActive ? 0.95 : 0.45))
            Text(mark)
                .font(.title.bold())
                .foregroundStyle(isActive ? color : color.opacity(0.35))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(
            isActive ? color.opacity(0.15) : .clear,
            in: RoundedRectangle(cornerRadius: 10, style: .continuous)
        )
    }
}

#Preview {
    TicTacToeView()
}
