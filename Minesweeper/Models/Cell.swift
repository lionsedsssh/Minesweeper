import Foundation

/// 扫雷棋盘中的单个格子
struct Cell: Identifiable {
    let id: String
    let row: Int
    let col: Int
    var isMine: Bool = false
    var isRevealed: Bool = false
    var isFlagged: Bool = false
    var neighborMineCount: Int = 0

    init(row: Int, col: Int) {
        self.id = "\(row)-\(col)"
        self.row = row
        self.col = col
    }

    var displayState: CellDisplayState {
        if isRevealed {
            if isMine {
                return .mine
            } else if neighborMineCount > 0 {
                return .number(neighborMineCount)
            } else {
                return .empty
            }
        } else if isFlagged {
            return .flagged
        } else {
            return .hidden
        }
    }
}

/// 格子的显示状态
enum CellDisplayState: Equatable {
    case hidden
    case flagged
    case mine
    case number(Int)
    case empty
}
