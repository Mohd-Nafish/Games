import SwiftUI

struct NebulaSignalOrbPadView: View {
    let highlightedOrb: Int?
    let isInteractive: Bool
    let onTap: (Int) -> Void

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 20), count: 2)

    var body: some View {
        LazyVGrid(columns: columns, spacing: 20) {
            ForEach(SignalOrbStyle.all) { orb in
                SignalOrbButton(
                    style: orb,
                    isHighlighted: highlightedOrb == orb.id,
                    isInteractive: isInteractive
                ) {
                    onTap(orb.id)
                }
            }
        }
        .padding(24)
    }
}

private struct SignalOrbButton: View {
    let style: SignalOrbStyle
    let isHighlighted: Bool
    let isInteractive: Bool
    let action: () -> Void

    @State private var pressed = false

    var body: some View {
        Button {
            guard isInteractive else { return }
            pressed = true
            action()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                pressed = false
            }
        } label: {
            ZStack {
                if isHighlighted {
                    Circle()
                        .stroke(Color(hue: style.hue, saturation: 0.9, brightness: 1), lineWidth: 4)
                        .frame(width: 148, height: 148)
                        .blur(radius: 2)
                        .opacity(0.8)
                }

                Circle()
                    .fill(
                        RadialGradient(
                            colors: [
                                Color(hue: style.hue, saturation: 0.85, brightness: 1).opacity(isHighlighted ? 0.95 : 0.55),
                                Color(hue: style.hue, saturation: 0.7, brightness: 0.5).opacity(0.25),
                                .clear
                            ],
                            center: .center,
                            startRadius: 0,
                            endRadius: 90
                        )
                    )
                    .frame(width: 130, height: 130)
                    .scaleEffect(isHighlighted ? 1.14 : (pressed ? 0.9 : 1))
                    .shadow(
                        color: Color(hue: style.hue, saturation: 0.9, brightness: 1).opacity(isHighlighted ? 0.9 : 0.35),
                        radius: isHighlighted ? 30 : 12
                    )

                Circle()
                    .stroke(Color(hue: style.hue, saturation: 0.8, brightness: 1).opacity(0.55), lineWidth: 3)
                    .frame(width: 88, height: 88)
                    .scaleEffect(isHighlighted ? 1.1 : 1)

                Circle()
                    .fill(Color.white.opacity(isHighlighted ? 0.4 : 0.12))
                    .frame(width: 22, height: 22)
                    .blur(radius: 2)
                    .offset(x: -18, y: -18)
            }
            .frame(maxWidth: .infinity)
            .aspectRatio(1, contentMode: .fit)
        }
        .buttonStyle(.plain)
        .disabled(!isInteractive)
        .animation(.spring(response: 0.28, dampingFraction: 0.62), value: isHighlighted)
        .animation(.spring(response: 0.2, dampingFraction: 0.7), value: pressed)
    }
}
