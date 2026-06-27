import SwiftUI

struct TicTacToeBoardView: View {
    let board: [TicTacToeMark]
    let winningLine: TicTacToeWinLine?
    let lastPlacedIndex: Int?
    let isInteractive: Bool
    let onTap: (Int) -> Void

    var body: some View {
        GeometryReader { proxy in
            let size = min(proxy.size.width, proxy.size.height)
            let cell = size / 3

            ZStack {
                boardGrid(size: size, cell: cell)

                if let winningLine {
                    WinLineView(indices: winningLine.indices, cellSize: cell, boardSize: size)
                }

                LazyVGrid(columns: Array(repeating: GridItem(.fixed(cell), spacing: 0), count: 3), spacing: 0) {
                    ForEach(0..<9, id: \.self) { index in
                        TicTacToeCellView(
                            mark: board[index],
                            isWinning: winningLine?.indices.contains(index) ?? false,
                            animatePlacement: lastPlacedIndex == index
                        )
                        .frame(width: cell, height: cell)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            guard isInteractive else { return }
                            onTap(index)
                        }
                    }
                }
                .frame(width: size, height: size)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func boardGrid(size: CGFloat, cell: CGFloat) -> some View {
        Canvas { context, canvasSize in
            let originX = (canvasSize.width - size) / 2
            let originY = (canvasSize.height - size) / 2
            let lineWidth: CGFloat = 4

            var path = Path()
            for index in 1...2 {
                let x = originX + cell * CGFloat(index)
                path.move(to: CGPoint(x: x, y: originY))
                path.addLine(to: CGPoint(x: x, y: originY + size))

                let y = originY + cell * CGFloat(index)
                path.move(to: CGPoint(x: originX, y: y))
                path.addLine(to: CGPoint(x: originX + size, y: y))
            }

            context.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [.purple.opacity(0.9), .cyan.opacity(0.8)]),
                    startPoint: .zero,
                    endPoint: CGPoint(x: size, y: size)
                ),
                lineWidth: lineWidth
            )

            let rect = CGRect(x: originX, y: originY, width: size, height: size)
            context.stroke(
                Path(roundedRect: rect, cornerRadius: 18),
                with: .color(.white.opacity(0.18)),
                lineWidth: 2
            )
        }
    }
}

private struct TicTacToeCellView: View {
    let mark: TicTacToeMark
    let isWinning: Bool
    let animatePlacement: Bool

    @State private var drawProgress: CGFloat = 0

    var body: some View {
        ZStack {
            if mark == .x {
                XMarkShape()
                    .trim(from: 0, to: drawProgress)
                    .stroke(
                        LinearGradient(colors: [.cyan, .blue], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: isWinning ? 10 : 8, lineCap: .round)
                    )
                    .shadow(color: .cyan.opacity(isWinning ? 0.9 : 0.5), radius: isWinning ? 14 : 8)
                    .padding(18)
            } else if mark == .o {
                Circle()
                    .trim(from: 0, to: drawProgress)
                    .stroke(
                        LinearGradient(colors: [.pink, .purple], startPoint: .topLeading, endPoint: .bottomTrailing),
                        style: StrokeStyle(lineWidth: isWinning ? 10 : 8, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .shadow(color: .pink.opacity(isWinning ? 0.9 : 0.5), radius: isWinning ? 14 : 8)
                    .padding(18)
            }
        }
        .scaleEffect(animatePlacement && drawProgress < 1 ? 0.92 : 1)
        .onAppear {
            guard mark != .empty else { return }
            drawProgress = 0
            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                drawProgress = 1
            }
        }
        .onChange(of: mark) { _, newMark in
            guard newMark != .empty else {
                drawProgress = 0
                return
            }
            drawProgress = 0
            withAnimation(.spring(response: 0.35, dampingFraction: 0.72)) {
                drawProgress = 1
            }
        }
    }
}

private struct XMarkShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        return path
    }
}

private struct WinLineView: View {
    let indices: [Int]
    let cellSize: CGFloat
    let boardSize: CGFloat

    @State private var progress: CGFloat = 0

    var body: some View {
        Canvas { context, canvasSize in
            let originX = (canvasSize.width - boardSize) / 2
            let originY = (canvasSize.height - boardSize) / 2
            let points = indices.map { center(for: $0, originX: originX, originY: originY) }

            var path = Path()
            path.move(to: points[0])
            path.addLine(to: points[2])

            context.stroke(
                path.trimmedPath(from: 0, to: progress),
                with: .color(.yellow.opacity(0.95)),
                style: StrokeStyle(lineWidth: 6, lineCap: .round)
            )
        }
        .shadow(color: .yellow.opacity(0.6), radius: 12)
        .onAppear {
            progress = 0
            withAnimation(.easeOut(duration: 0.45)) {
                progress = 1
            }
        }
    }

    private func center(for index: Int, originX: CGFloat, originY: CGFloat) -> CGPoint {
        let row = index / 3
        let col = index % 3
        return CGPoint(
            x: originX + (CGFloat(col) + 0.5) * cellSize,
            y: originY + (CGFloat(row) + 0.5) * cellSize
        )
    }
}
