import SwiftUI

struct TicTacToeResultView: View {
    let outcome: TicTacToeOutcome
    let gameMode: TicTacToeMode
    let onRematch: () -> Void
    let onMenu: () -> Void

    @State private var revealed = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.82)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Text(title)
                    .font(.system(size: 38, weight: .black, design: .rounded))
                    .foregroundStyle(titleGradient)
                    .scaleEffect(revealed ? 1 : 1.4)
                    .opacity(revealed ? 1 : 0)

                Text(subtitle)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))
                    .opacity(revealed ? 1 : 0)

                VStack(spacing: 12) {
                    Button(action: onRematch) {
                        Text("REMATCH")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [.cyan, .purple], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                            .foregroundStyle(.white)
                    }

                    Button(action: onMenu) {
                        Text("MAIN MENU")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
                .padding(.top, 8)
                .offset(y: revealed ? 0 : 30)
                .opacity(revealed ? 1 : 0)
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                revealed = true
            }
        }
    }

    private var title: String {
        switch outcome {
        case .ongoing: return ""
        case .draw: return "DRAW"
        case let .win(mark):
            switch gameMode {
            case .vsComputer:
                return mark == .x ? "YOU WIN!" : "YOU LOSE"
            case .twoPlayer:
                return mark == .x ? "PLAYER 1 WINS!" : "PLAYER 2 WINS!"
            }
        }
    }

    private var subtitle: String {
        switch outcome {
        case .ongoing: return ""
        case .draw: return "A perfect stalemate."
        case let .win(mark):
            switch gameMode {
            case .vsComputer:
                return mark == .x ? "Three in a row. Nice work." : "The cosmos outplayed you."
            case .twoPlayer:
                return mark == .x ? "X got three in a row." : "O got three in a row."
            }
        }
    }

    private var titleGradient: LinearGradient {
        switch outcome {
        case .ongoing:
            return LinearGradient(colors: [.white, .white], startPoint: .leading, endPoint: .trailing)
        case .draw:
            return LinearGradient(colors: [.white, .gray], startPoint: .leading, endPoint: .trailing)
        case let .win(mark):
            if mark == .x {
                return LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing)
            }
            return LinearGradient(colors: [.pink, .red], startPoint: .leading, endPoint: .trailing)
        }
    }
}
