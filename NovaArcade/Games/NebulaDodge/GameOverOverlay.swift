import SwiftUI

struct GameOverOverlay: View {
    let score: Int
    let bestScore: Int
    let isNewBest: Bool
    let onRetry: () -> Void
    let onMenu: () -> Void

    @State private var revealed = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.88)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("GAME OVER")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.red, .orange, .yellow],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .scaleEffect(revealed ? 1 : 1.6)
                    .opacity(revealed ? 1 : 0)

                Text("You got hit!")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.55))

                VStack(spacing: 8) {
                    Text("FINAL SCORE")
                        .font(.caption.bold())
                        .foregroundStyle(.white.opacity(0.45))

                    Text("\(score)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .contentTransition(.numericText())

                    if isNewBest {
                        Label("NEW BEST!", systemImage: "crown.fill")
                            .font(.headline.bold())
                            .foregroundStyle(.yellow)
                            .symbolEffect(.bounce, value: revealed)
                    } else {
                        Text("Best: \(bestScore)")
                            .font(.subheadline)
                            .foregroundStyle(.mint)
                    }
                }
                .offset(y: revealed ? 0 : 30)
                .opacity(revealed ? 1 : 0)

                VStack(spacing: 12) {
                    Button(action: onRetry) {
                        Text("TRY AGAIN")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [.cyan, .blue], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                            .foregroundStyle(.white)
                            .shadow(color: .cyan.opacity(0.4), radius: 12, y: 6)
                    }

                    Button(action: onMenu) {
                        Text("MAIN MENU")
                            .font(.subheadline.bold())
                            .foregroundStyle(.white.opacity(0.65))
                    }
                }
                .padding(.top, 4)
                .offset(y: revealed ? 0 : 40)
                .opacity(revealed ? 1 : 0)
            }
            .padding(28)
            .background(
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(Color(red: 0.06, green: 0.07, blue: 0.12).opacity(0.95))
                    .overlay(
                        RoundedRectangle(cornerRadius: 28, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.1), lineWidth: 1)
                    )
            )
            .padding(.horizontal, 28)
        }
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.75)) {
                revealed = true
            }
        }
    }
}
