import SwiftUI

struct TicTacToeMenuView: View {
    let wins: Int
    let losses: Int
    let draws: Int
    let onSelectMode: (TicTacToeMode) -> Void

    @State private var glowPulse = false

    var body: some View {
        VStack(spacing: 0) {
            Spacer()
            VStack(spacing: 6) {
                
                Text("COSMIC")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .tracking(6)
                    .foregroundStyle(.purple.opacity(0.85))

                Text("TIC-TAC-TOE")
                    .font(.system(size: 40, weight: .black, design: .rounded))
                    .foregroundStyle(
                        LinearGradient(colors: [.cyan, .purple, .pink], startPoint: .leading, endPoint: .trailing)
                    )
                    .shadow(color: .cyan.opacity(glowPulse ? 0.55 : 0.2), radius: glowPulse ? 18 : 8)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: glowPulse)
            }
            .frame(height: 90)

            Text("Choose a game mode.\nX always goes first.")
                .font(.subheadline)
                .multilineTextAlignment(.center)
                .foregroundStyle(.white.opacity(0.7))
                .padding(.horizontal, 36)
                .padding(.top, 20)
            
            miniBoardDemo
                .padding(.top, 28)
            VStack(spacing: 12) {
                modeButton(
                    title: "VS COMPUTER",
                    subtitle: "Face the cosmic AI",
                    icon: "cpu",
                    colors: [.cyan, .purple]
                ) {
                    onSelectMode(.vsComputer)
                }
                modeButton(
                    title: "TWO PLAYER",
                    subtitle: "Play on the same device",
                    icon: "person.2.fill",
                    colors: [.pink, .purple]
                ) {
                    onSelectMode(.twoPlayer)
                }
            }
            .padding(.horizontal, 24)
            .padding(.top, 32)

            if wins + losses + draws > 0 {
                VStack(spacing: 6) {
                    Text("VS COMPUTER RECORD")
                        .font(.caption2.bold())
                        .foregroundStyle(.white.opacity(0.4))

                    HStack(spacing: 16) {
                        statPill(title: "Wins", value: wins, color: .cyan)
                        statPill(title: "Losses", value: losses, color: .pink)
                        statPill(title: "Draws", value: draws, color: .white.opacity(0.7))
                    }
                }
                .padding(.top, 22)
            }

            Spacer()
        }
        .onAppear { glowPulse = true }
    }

    private func modeButton(
        title: String,
        subtitle: String,
        icon: String,
        colors: [Color],
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Image(systemName: icon)
                    .font(.title2)
                    .frame(width: 36)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline.bold())
                    Text(subtitle)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.6))
            }
            .frame(maxWidth: .infinity)
            .padding(.horizontal, 18)
            .padding(.vertical, 16)
            .background(
                LinearGradient(colors: colors, startPoint: .leading, endPoint: .trailing),
                in: RoundedRectangle(cornerRadius: 18, style: .continuous)
            )
            .foregroundStyle(.white)
            .shadow(color: colors[0].opacity(0.35), radius: 12, y: 6)
        }
        .buttonStyle(TicTacToePressableStyle())
    }

    private var miniBoardDemo: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(.white.opacity(0.15), lineWidth: 2)
                .frame(width: 120, height: 120)

            XMarkDemo()
                .stroke(.cyan, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(width: 28, height: 28)
                .offset(x: -30, y: -30)

            Circle()
                .stroke(.pink, lineWidth: 5)
                .frame(width: 28, height: 28)
                .offset(x: 30, y: -30)

            XMarkDemo()
                .stroke(.cyan, style: StrokeStyle(lineWidth: 5, lineCap: .round))
                .frame(width: 28, height: 28)

            Circle()
                .stroke(.pink, lineWidth: 5)
                .frame(width: 28, height: 28)
                .offset(x: -30, y: 30)

            Circle()
                .stroke(.pink, lineWidth: 5)
                .frame(width: 28, height: 28)
                .offset(x: 30, y: 30)
        }
    }

    private func statPill(title: String, value: Int, color: Color) -> some View {
        VStack(spacing: 2) {
            Text("\(value)")
                .font(.headline.bold())
                .foregroundStyle(color)
            Text(title)
                .font(.caption2)
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(.white.opacity(0.08), in: Capsule())
    }
}

private struct XMarkDemo: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

private struct TicTacToePressableStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.94 : 1)
            .animation(.spring(response: 0.25, dampingFraction: 0.7), value: configuration.isPressed)
    }
}


