import SwiftUI

struct GravityFlipGameOverView: View {
    let score: Int
    let bestScore: Int
    let isNewBest: Bool
    let onRetry: () -> Void
    let onMenu: () -> Void

    @State private var revealed = false

    var body: some View {
        ZStack {
            Color.black.opacity(0.86)
                .ignoresSafeArea()

            VStack(spacing: 22) {
                Text("GRAVITY COLLAPSE")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing)
                    )
                    .scaleEffect(revealed ? 1 : 1.5)
                    .opacity(revealed ? 1 : 0)

                Text("You cleared \(score) gates")
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.6))

                VStack(spacing: 8) {
                    Text("\(score)")
                        .font(.system(size: 64, weight: .black, design: .rounded))
                        .foregroundStyle(.white)

                    if isNewBest {
                        Label("NEW BEST!", systemImage: "crown.fill")
                            .font(.headline.bold())
                            .foregroundStyle(.yellow)
                    } else if bestScore > 0 {
                        Text("Best: \(bestScore)")
                            .font(.subheadline)
                            .foregroundStyle(.mint)
                    }
                }
                .opacity(revealed ? 1 : 0)
                .offset(y: revealed ? 0 : 24)

                VStack(spacing: 12) {
                    Button(action: onRetry) {
                        Text("TRY AGAIN")
                            .font(.headline.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                LinearGradient(colors: [.pink, .purple], startPoint: .leading, endPoint: .trailing),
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
                .padding(.top, 4)
                .opacity(revealed ? 1 : 0)
                .offset(y: revealed ? 0 : 30)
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
