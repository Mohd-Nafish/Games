import SwiftUI

struct OrbitalShooterHUD: View {
    let score: Int
    let combo: Int
    let bestScore: Int
    let lives: Int
    let wave: Int

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 4) {
                Text("SCORE")
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.45))

                Text("\(score)")
                    .font(.system(size: 32, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()
                    .frame(height: 38, alignment: .leading)

                Text(combo > 1 ? "×\(combo) COMBO" : " ")
                    .font(.caption.bold())
                    .foregroundStyle(combo > 1 ? .orange : .clear)
                    .frame(height: 16, alignment: .leading)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 8) {
                HStack(spacing: 4) {
                    ForEach(0..<3, id: \.self) { index in
                        Image(systemName: index < lives ? "heart.fill" : "heart")
                            .foregroundStyle(index < lives ? .red : .white.opacity(0.25))
                            .font(.caption)
                    }
                }

                Text("WAVE \(wave)")
                    .font(.caption.bold())
                    .foregroundStyle(.orange.opacity(0.8))

                Text(bestScore > 0 ? "Best \(bestScore)" : " ")
                    .font(.caption2)
                    .foregroundStyle(bestScore > 0 ? .white.opacity(0.4) : .clear)
                    .frame(height: 14, alignment: .trailing)
            }
        }
        .padding(.horizontal, 20)
        .padding(.top, 8)
        .padding(.bottom, 12)
        .background(
            LinearGradient(
                colors: [.black.opacity(0.55), .clear],
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}
