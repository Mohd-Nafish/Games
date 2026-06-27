import SwiftUI

struct NebulaSignalHUD: View {
    let score: Int
    let bestScore: Int
    let statusMessage: String

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SEQUENCE")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.45))
                    Text("\(score)")
                        .font(.system(size: 34, weight: .black, design: .rounded))
                        .foregroundStyle(.white)
                        .monospacedDigit()
                }

                Spacer()

                if bestScore > 0 {
                    VStack(alignment: .trailing, spacing: 2) {
                        Text("BEST")
                            .font(.caption2.bold())
                            .foregroundStyle(.white.opacity(0.45))
                        Text("\(bestScore)")
                            .font(.headline.bold())
                            .foregroundStyle(.mint)
                    }
                }
            }

            Text(statusMessage)
                .font(.caption.bold())
                .foregroundStyle(.cyan.opacity(0.85))
                .frame(maxWidth: .infinity, alignment: .center)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(
            LinearGradient(colors: [.black.opacity(0.55), .clear], startPoint: .top, endPoint: .bottom)
        )
    }
}
