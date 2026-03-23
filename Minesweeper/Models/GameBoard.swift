import Foundation

/// 游戏状态
enum GameState {
    case ready
    case playing
    case won
    case lost
}

/// 扫雷棋盘核心逻辑
class GameBoard: ObservableObject {
    let rows: Int
    let cols: Int
    let totalMines: Int

    @Published var cells: [[Cell]]
    @Published var gameState: GameState = .ready
    @Published var flagCount: Int = 0

    private var isFirstMove = true

    init(difficulty: Difficulty) {
        self.rows = difficulty.rows
        self.cols = difficulty.cols
        self.totalMines = difficulty.mines
        self.cells = (0..<difficulty.rows).map { row in
            (0..<difficulty.cols).map { col in
                Cell(row: row, col: col)
            }
        }
    }

    func resetBoard() {
        cells = (0..<rows).map { row in
            (0..<cols).map { col in
                Cell(row: row, col: col)
            }
        }
        gameState = .ready
        flagCount = 0
        isFirstMove = true
    }

    // MARK: - 玩家操作

    /// 揭开格子
    func reveal(row: Int, col: Int) {
        guard gameState == .ready || gameState == .playing else { return }
        guard isValidPosition(row: row, col: col) else { return }
        guard !cells[row][col].isRevealed && !cells[row][col].isFlagged else { return }

        if isFirstMove {
            placeMines(excludingRow: row, excludingCol: col)
            calculateNeighborCounts()
            isFirstMove = false
            gameState = .playing
        }

        cells[row][col].isRevealed = true

        if cells[row][col].isMine {
            gameState = .lost
            revealAllMines()
            return
        }

        // 如果周围没有地雷，自动展开
        if cells[row][col].neighborMineCount == 0 {
            floodReveal(row: row, col: col)
        }

        checkWin()
    }

    /// 标记/取消标记旗帜
    func toggleFlag(row: Int, col: Int) {
        guard gameState == .ready || gameState == .playing else { return }
        guard isValidPosition(row: row, col: col) else { return }
        guard !cells[row][col].isRevealed else { return }

        cells[row][col].isFlagged.toggle()
        flagCount += cells[row][col].isFlagged ? 1 : -1

        if gameState == .ready {
            gameState = .playing
        }
    }

    // MARK: - 内部逻辑

    /// 放置地雷，确保第一次点击位置及其周围没有地雷
    private func placeMines(excludingRow: Int, excludingCol: Int) {
        let excludePositions = neighbors(of: excludingRow, col: excludingCol) + [(excludingRow, excludingCol)]
        var minesPlaced = 0

        while minesPlaced < totalMines {
            let r = Int.random(in: 0..<rows)
            let c = Int.random(in: 0..<cols)

            if !cells[r][c].isMine &&
                !excludePositions.contains(where: { $0.0 == r && $0.1 == c }) {
                cells[r][c].isMine = true
                minesPlaced += 1
            }
        }
    }

    /// 计算每个格子周围的地雷数
    private func calculateNeighborCounts() {
        for row in 0..<rows {
            for col in 0..<cols {
                if !cells[row][col].isMine {
                    cells[row][col].neighborMineCount = neighbors(of: row, col: col)
                        .filter { cells[$0.0][$0.1].isMine }
                        .count
                }
            }
        }
    }

    /// 自动展开空白区域（洪水填充算法）
    private func floodReveal(row: Int, col: Int) {
        for (nr, nc) in neighbors(of: row, col: col) {
            if !cells[nr][nc].isRevealed && !cells[nr][nc].isFlagged && !cells[nr][nc].isMine {
                cells[nr][nc].isRevealed = true
                if cells[nr][nc].neighborMineCount == 0 {
                    floodReveal(row: nr, col: nc)
                }
            }
        }
    }

    /// 游戏失败时揭示所有地雷
    private func revealAllMines() {
        for row in 0..<rows {
            for col in 0..<cols {
                if cells[row][col].isMine {
                    cells[row][col].isRevealed = true
                }
            }
        }
    }

    /// 检查是否胜利
    private func checkWin() {
        let unrevealedNonMines = cells.flatMap { $0 }.filter { !$0.isMine && !$0.isRevealed }
        if unrevealedNonMines.isEmpty {
            gameState = .won
            // 胜利时自动标记所有地雷
            for row in 0..<rows {
                for col in 0..<cols {
                    if cells[row][col].isMine && !cells[row][col].isFlagged {
                        cells[row][col].isFlagged = true
                        flagCount += 1
                    }
                }
            }
        }
    }

    /// 获取指定位置的相邻格子
    private func neighbors(of row: Int, col: Int) -> [(Int, Int)] {
        var result: [(Int, Int)] = []
        for dr in -1...1 {
            for dc in -1...1 {
                if dr == 0 && dc == 0 { continue }
                let nr = row + dr
                let nc = col + dc
                if isValidPosition(row: nr, col: nc) {
                    result.append((nr, nc))
                }
            }
        }
        return result
    }

    private func isValidPosition(row: Int, col: Int) -> Bool {
        row >= 0 && row < rows && col >= 0 && col < cols
    }
}
