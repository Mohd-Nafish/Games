import SwiftUI

struct GravityFlipHUD: View {
    let score: Int
    let bestScore: Int
    let speed: CGFloat

    var body: some View {
        HStack(alignment: .top) {
            VStack(alignment: .leading, spacing: 2) {
                Text("GATES")
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.45))
                Text("\(score)")
                    .font(.system(size: 34, weight: .black, design: .rounded))
                    .foregroundStyle(.white)
                    .monospacedDigit()
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("VELOCITY")
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.45))
                Text("\(Int(speed))")
                    .font(.headline.bold())
                    .foregroundStyle(.pink)
                    .monospacedDigit()
            }

            if bestScore > 0 {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("BEST")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.45))
                    Text("\(bestScore)")
                        .font(.headline.bold())
                        .foregroundStyle(.mint)
                }
                .padding(.leading, 12)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
        )
    }
}
