import SwiftUI

enum TicTacToePhase {
    case menu
    case playing
    case finished
}

enum TicTacToeMode: Equatable {
    case vsComputer
    case twoPlayer
}

enum TicTacToeMark: Equatable {
    case empty
    case x
    case o
}

enum TicTacToeOutcome: Equatable {
    case ongoing
    case win(TicTacToeMark)
    case draw
}

struct TicTacToeWinLine: Equatable {
    let indices: [Int]
}
