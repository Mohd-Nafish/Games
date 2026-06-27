import SwiftUI

@Observable
@MainActor
final class TicTacToeEngine {
    var phase: TicTacToePhase = .menu
    var gameMode: TicTacToeMode = .vsComputer
    var board: [TicTacToeMark] = Array(repeating: .empty, count: 9)
    var outcome: TicTacToeOutcome = .ongoing
    var winningLine: TicTacToeWinLine?
    var lastPlacedIndex: Int?
    var currentTurn: TicTacToeMark = .x
    var isCPUMoving = false
    var roundID = 0

    var wins = UserDefaults.standard.integer(forKey: "ticTacToeWins")
    var losses = UserDefaults.standard.integer(forKey: "ticTacToeLosses")
    var draws = UserDefaults.standard.integer(forKey: "ticTacToeDraws")

    private let winPatterns: [[Int]] = [
        [0, 1, 2], [3, 4, 5], [6, 7, 8],
        [0, 3, 6], [1, 4, 7], [2, 5, 8],
        [0, 4, 8], [2, 4, 6]
    ]

    func startRound(mode: TicTacToeMode) {
        gameMode = mode
        board = Array(repeating: .empty, count: 9)
        outcome = .ongoing
        winningLine = nil
        lastPlacedIndex = nil
        currentTurn = .x
        isCPUMoving = false
        phase = .playing
        roundID += 1
        SoundManager.shared.playStart()
        GameHaptics.medium()
    }

    func returnToMenu() {
        phase = .menu
        isCPUMoving = false
    }

    func tapCell(at index: Int) {
        guard phase == .playing,
              outcome == .ongoing,
              !isCPUMoving,
              board.indices.contains(index),
              board[index] == .empty else { return }

        switch gameMode {
        case .twoPlayer:
            handleTwoPlayerTap(at: index)
        case .vsComputer:
            handleComputerModeTap(at: index)
        }
    }

    private func handleTwoPlayerTap(at index: Int) {
        place(mark: currentTurn, at: index)
        SoundManager.shared.playScoreBlip()
        GameHaptics.light()

        guard outcome == .ongoing else {
            finishRound()
            return
        }

        currentTurn = currentTurn == .x ? .o : .x
    }

    private func handleComputerModeTap(at index: Int) {
        place(mark: .x, at: index)
        SoundManager.shared.playScoreBlip()
        GameHaptics.light()

        guard outcome == .ongoing else {
            finishRound()
            return
        }

        isCPUMoving = true
        Task {
            try? await Task.sleep(for: .milliseconds(420))
            guard phase == .playing, outcome == .ongoing, gameMode == .vsComputer else {
                isCPUMoving = false
                return
            }
            let cpuIndex = bestMove(for: .o)
            place(mark: .o, at: cpuIndex)
            SoundManager.shared.playNearMiss(combo: 1)
            isCPUMoving = false
            if outcome != .ongoing {
                finishRound()
            }
        }
    }

    private func place(mark: TicTacToeMark, at index: Int) {
        board[index] = mark
        lastPlacedIndex = index
        evaluateBoard()
    }

    private func evaluateBoard() {
        for pattern in winPatterns {
            let marks = pattern.map { board[$0] }
            if marks[0] != .empty, marks[0] == marks[1], marks[1] == marks[2] {
                outcome = .win(marks[0])
                winningLine = TicTacToeWinLine(indices: pattern)
                return
            }
        }

        if !board.contains(.empty) {
            outcome = .draw
            winningLine = nil
        }
    }

    private func finishRound() {
        phase = .finished

        guard gameMode == .vsComputer else {
            switch outcome {
            case .win:
                SoundManager.shared.playComboMilestone(level: 1)
                GameHaptics.success()
            case .draw:
                SoundManager.shared.playMenuReturn()
                GameHaptics.medium()
            case .ongoing:
                break
            }
            return
        }

        switch outcome {
        case .ongoing:
            break
        case .draw:
            draws += 1
            UserDefaults.standard.set(draws, forKey: "ticTacToeDraws")
            SoundManager.shared.playMenuReturn()
            GameHaptics.medium()
        case let .win(mark):
            if mark == .x {
                wins += 1
                UserDefaults.standard.set(wins, forKey: "ticTacToeWins")
                SoundManager.shared.playComboMilestone(level: 1)
                GameHaptics.success()
            } else {
                losses += 1
                UserDefaults.standard.set(losses, forKey: "ticTacToeLosses")
                SoundManager.shared.playDeath()
                GameHaptics.error()
            }
        }
    }

    // MARK: - AI

    private func bestMove(for mark: TicTacToeMark) -> Int {
        let opponent: TicTacToeMark = mark == .x ? .o : .x
        var bestScore = Int.min
        var bestIndex = availableMoves().first ?? 0

        for index in availableMoves() {
            var trial = board
            trial[index] = mark
            let score = minimax(board: trial, isMaximizing: false, ai: mark, human: opponent)
            if score > bestScore {
                bestScore = score
                bestIndex = index
            }
        }
        return bestIndex
    }

    private func minimax(board: [TicTacToeMark], isMaximizing: Bool, ai: TicTacToeMark, human: TicTacToeMark) -> Int {
        switch evaluate(board: board, ai: ai, human: human) {
        case .ongoing:
            break
        case .draw:
            return 0
        case let .win(winner):
            return winner == ai ? 10 : -10
        }

        let moves = availableMoves(in: board)
        if isMaximizing {
            var best = Int.min
            for index in moves {
                var next = board
                next[index] = ai
                best = max(best, minimax(board: next, isMaximizing: false, ai: ai, human: human))
            }
            return best
        }

        var best = Int.max
        for index in moves {
            var next = board
            next[index] = human
            best = min(best, minimax(board: next, isMaximizing: true, ai: ai, human: human))
        }
        return best
    }

    private func evaluate(board: [TicTacToeMark], ai: TicTacToeMark, human: TicTacToeMark) -> TicTacToeOutcome {
        for pattern in winPatterns {
            let marks = pattern.map { board[$0] }
            if marks[0] != .empty, marks[0] == marks[1], marks[1] == marks[2] {
                return .win(marks[0])
            }
        }
        if !board.contains(.empty) { return .draw }
        return .ongoing
    }

    private func availableMoves(in board: [TicTacToeMark]? = nil) -> [Int] {
        let source = board ?? self.board
        return source.indices.filter { source[$0] == .empty }
    }
}
