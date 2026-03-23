import SwiftUI
import Combine

/// 游戏视图模型，管理游戏状态和交互
class GameViewModel: ObservableObject {
    @Published var board: GameBoard
    @Published var difficulty: Difficulty = .beginner
    @Published var elapsedTime: Int = 0
    @Published var flagMode: Bool = false

    private var timer: AnyCancellable?
    private var boardCancellable: AnyCancellable?

    var remainingMines: Int {
        board.totalMines - board.flagCount
    }

    init() {
        let initialDifficulty = Difficulty.beginner
        self.board = GameBoard(difficulty: initialDifficulty)
        setupBoardObserver()
    }

    // MARK: - 公开方法

    func changeDifficulty(_ newDifficulty: Difficulty) {
        difficulty = newDifficulty
        newGame()
    }

    func newGame() {
        stopTimer()
        elapsedTime = 0
        flagMode = false
        board = GameBoard(difficulty: difficulty)
        setupBoardObserver()
    }

    /// 处理格子点击（iOS 点击 / macOS 左键点击）
    func handleCellTap(row: Int, col: Int) {
        if flagMode {
            board.toggleFlag(row: row, col: col)
        } else {
            board.reveal(row: row, col: col)
        }
        handlePostAction()
    }

    /// 处理长按（iOS 长按标旗）
    func handleCellLongPress(row: Int, col: Int) {
        board.toggleFlag(row: row, col: col)
        handlePostAction()
    }

    /// 处理右键点击（macOS 标旗）
    func handleRightClick(row: Int, col: Int) {
        board.toggleFlag(row: row, col: col)
        handlePostAction()
    }

    // MARK: - 私有方法

    private func handlePostAction() {
        if board.gameState == .playing && timer == nil {
            startTimer()
        }
        if board.gameState == .won || board.gameState == .lost {
            stopTimer()
        }
    }

    private func setupBoardObserver() {
        boardCancellable?.cancel()
        boardCancellable = board.objectWillChange.sink { [weak self] _ in
            self?.objectWillChange.send()
        }
    }

    private func startTimer() {
        timer = Timer.publish(every: 1, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                if self.elapsedTime < 999 {
                    self.elapsedTime += 1
                }
            }
    }

    private func stopTimer() {
        timer?.cancel()
        timer = nil
    }
}
