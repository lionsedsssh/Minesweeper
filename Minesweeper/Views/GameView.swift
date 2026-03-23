import SwiftUI

/// 游戏主视图
struct GameView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        VStack(spacing: 0) {
            // 难度选择栏
            difficultyBar
                .padding(.horizontal, 16)
                .padding(.top, 12)
                .padding(.bottom, 8)

            Divider()

            // 顶部信息栏
            HeaderView(viewModel: viewModel)

            Divider()

            // 棋盘
            GeometryReader { geometry in
                ScrollView([.horizontal, .vertical], showsIndicators: true) {
                    boardView(in: geometry.size)
                        .padding(12)
                }
            }

            #if os(iOS)
            Divider()
            flagToggleBar
            #endif
        }
        .background(Color(white: 0.97).opacity(0.5))
        #if os(macOS)
        .frame(minWidth: 420, idealWidth: 600, minHeight: 520, idealHeight: 700)
        #endif
    }

    // MARK: - 难度选择

    private var difficultyBar: some View {
        HStack(spacing: 10) {
            ForEach(Difficulty.allCases) { diff in
                Button(action: { viewModel.changeDifficulty(diff) }) {
                    Text(diff.rawValue)
                        .font(.system(size: 14, weight: viewModel.difficulty == diff ? .bold : .regular))
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(viewModel.difficulty == diff
                                    ? Color.accentColor.opacity(0.15)
                                    : Color.gray.opacity(0.1))
                        )
                        .foregroundColor(viewModel.difficulty == diff ? .accentColor : .primary)
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    // MARK: - 棋盘

    private func boardView(in availableSize: CGSize) -> some View {
        let cellSize = calculateCellSize(in: availableSize)

        return VStack(spacing: 2) {
            ForEach(0..<viewModel.board.rows, id: \.self) { row in
                HStack(spacing: 2) {
                    ForEach(0..<viewModel.board.cols, id: \.self) { col in
                        cellView(row: row, col: col, cellSize: cellSize)
                    }
                }
            }
        }
    }

    private func cellView(row: Int, col: Int, cellSize: CGFloat) -> some View {
        let cell = viewModel.board.cells[row][col]

        return CellView(cell: cell, cellSize: cellSize, gameState: viewModel.board.gameState)
            #if os(iOS)
            .onTapGesture {
                viewModel.handleCellTap(row: row, col: col)
            }
            .onLongPressGesture(minimumDuration: 0.3) {
                viewModel.handleCellLongPress(row: row, col: col)
            }
            #endif
            #if os(macOS)
            .overlay(
                CellClickOverlay(
                    onLeftClick: { viewModel.handleCellTap(row: row, col: col) },
                    onRightClick: { viewModel.handleRightClick(row: row, col: col) }
                )
            )
            #endif
    }

    /// 根据可用空间和难度计算格子大小
    private func calculateCellSize(in size: CGSize) -> CGFloat {
        let maxCellWidth = (size.width - 24 - CGFloat(viewModel.board.cols - 1) * 2) / CGFloat(viewModel.board.cols)
        let maxCellHeight = (size.height - 24 - CGFloat(viewModel.board.rows - 1) * 2) / CGFloat(viewModel.board.rows)
        let fittedSize = min(maxCellWidth, maxCellHeight)

        #if os(iOS)
        let preferred: CGFloat = 36
        let minimum: CGFloat = 28
        #else
        let preferred: CGFloat = 30
        let minimum: CGFloat = 22
        #endif

        if fittedSize >= preferred {
            return preferred
        } else if fittedSize >= minimum {
            return fittedSize
        } else {
            return preferred // 使用首选大小，启用滚动
        }
    }

    // MARK: - iOS 标旗切换

    #if os(iOS)
    private var flagToggleBar: some View {
        HStack {
            Spacer()
            Button(action: { viewModel.flagMode.toggle() }) {
                HStack(spacing: 8) {
                    Image(systemName: viewModel.flagMode ? "flag.fill" : "hand.tap")
                        .font(.system(size: 18))
                    Text(viewModel.flagMode ? "标旗模式" : "揭开模式")
                        .font(.system(size: 15, weight: .medium))
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(
                    RoundedRectangle(cornerRadius: 10)
                        .fill(viewModel.flagMode ? Color.red.opacity(0.15) : Color.accentColor.opacity(0.15))
                )
                .foregroundColor(viewModel.flagMode ? .red : .accentColor)
            }
            .buttonStyle(.plain)
            Spacer()
        }
        .padding(.vertical, 10)
    }
    #endif
}

// MARK: - macOS 鼠标点击支持

#if os(macOS)
import AppKit

/// macOS 左键 + 右键点击覆盖视图
struct CellClickOverlay: NSViewRepresentable {
    let onLeftClick: () -> Void
    let onRightClick: () -> Void

    func makeNSView(context: Context) -> CellClickNSView {
        let view = CellClickNSView()
        view.onLeftClick = onLeftClick
        view.onRightClick = onRightClick
        return view
    }

    func updateNSView(_ nsView: CellClickNSView, context: Context) {
        nsView.onLeftClick = onLeftClick
        nsView.onRightClick = onRightClick
    }

    class CellClickNSView: NSView {
        var onLeftClick: (() -> Void)?
        var onRightClick: (() -> Void)?

        override func mouseDown(with event: NSEvent) {
            onLeftClick?()
        }

        override func rightMouseDown(with event: NSEvent) {
            onRightClick?()
        }

        override func acceptsFirstMouse(for event: NSEvent?) -> Bool {
            return true
        }
    }
}
#endif
