import SwiftUI

struct OrbitalShooterGameOverView: View {
    let score: Int
    let bestScore: Int
    let wave: Int
    let isNewBest: Bool
    let onRetry: () -> Void
    let onMenu: () -> Void

    @State private var revealed = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.88)
                .ignoresSafeArea()

            VStack(spacing: 24) {
                Text("DESTROYED")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.orange, .red, .pink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .scaleEffect(revealed ? 1 : 1.6)
                    .opacity(revealed ? 1 : 0)

                Text("Wave \(wave) breached your defenses")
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
                            .foregroundStyle(.orange)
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
                                LinearGradient(colors: [.orange, .red], startPoint: .leading, endPoint: .trailing),
                                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
                            )
                            .foregroundStyle(.white)
                            .shadow(color: .orange.opacity(0.4), radius: 12, y: 6)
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
            .padding(.horizontal, 32)
        }
        .onAppear {
            withAnimation(.spring(response: 0.55, dampingFraction: 0.72)) {
                revealed = true
            }
        }
    }
}
