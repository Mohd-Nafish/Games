import SwiftUI

struct GameHUD: View {
    let score: Int
    let combo: Int
    let bestScore: Int
    let gameTime: TimeInterval

    var body: some View {
        VStack(spacing: 10) {
            HStack(spacing: 0) {
                scoreTile(
                    label: "Score",
                    value: "\(score)",
                    valueColor: .white
                )

                Spacer(minLength: 12)

                Text(timeString)
                    .font(.system(size: 15, weight: .semibold, design: .monospaced))
                    .foregroundStyle(.white.opacity(0.9))
                    .padding(.horizontal, 14)
                    .padding(.vertical, 8)
                    .background(.white.opacity(0.12), in: Capsule())

                Spacer(minLength: 12)

                scoreTile(
                    label: "Best",
                    value: "\(bestScore)",
                    valueColor: .mint
                )
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background {
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(Color.black.opacity(0.55))
                    .overlay {
                        RoundedRectangle(cornerRadius: 22, style: .continuous)
                            .strokeBorder(.white.opacity(0.18), lineWidth: 1)
                    }
            }
            .padding(.horizontal, 16)

            HStack {
                if combo > 1 {
                    Label("Combo ×\(combo)", systemImage: "bolt.fill")
                        .font(.caption.bold())
                        .foregroundStyle(.yellow)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(.yellow.opacity(0.18), in: Capsule())
                        .transition(.scale.combined(with: .opacity))
                }
                Spacer()
            }
            .padding(.horizontal, 20)

            Spacer()
        }
        .padding(.top, 4)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: combo)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: score)
    }

    private func scoreTile(label: String, value: String, valueColor: Color) -> some View {
        VStack(alignment: .center, spacing: 3) {
            Text(label.uppercased())
                .font(.caption2.weight(.bold))
                .foregroundStyle(.white.opacity(0.75))
                .tracking(0.6)

            Text(value)
                .font(.system(size: 28, weight: .black, design: .rounded))
                .foregroundStyle(valueColor)
                .contentTransition(.numericText())
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(minWidth: 64)
    }

    private var timeString: String {
        let seconds = Int(gameTime)
        return String(format: "%d:%02d", seconds / 60, seconds % 60)
    }
}
