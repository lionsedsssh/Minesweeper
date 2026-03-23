import SwiftUI

/// 单个格子的视图
struct CellView: View {
    let cell: Cell
    let cellSize: CGFloat
    let gameState: GameState

    var body: some View {
        ZStack {
            cellBackground
            cellContent
        }
        .frame(width: cellSize, height: cellSize)
    }

    // MARK: - 背景

    @ViewBuilder
    private var cellBackground: some View {
        switch cell.displayState {
        case .hidden, .flagged:
            RoundedRectangle(cornerRadius: 3)
                .fill(
                    LinearGradient(
                        colors: [Color.gray.opacity(0.35), Color.gray.opacity(0.45)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(
                            LinearGradient(
                                colors: [.white.opacity(0.5), .clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: .black.opacity(0.15), radius: 1, x: 1, y: 1)

        case .mine:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.red.opacity(0.35))
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(Color.red.opacity(0.5), lineWidth: 0.5)
                )

        case .number, .empty:
            RoundedRectangle(cornerRadius: 3)
                .fill(Color.gray.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 3)
                        .strokeBorder(Color.gray.opacity(0.3), lineWidth: 0.5)
                )
        }
    }

    // MARK: - 内容

    @ViewBuilder
    private var cellContent: some View {
        switch cell.displayState {
        case .hidden:
            EmptyView()

        case .flagged:
            Image(systemName: "flag.fill")
                .font(.system(size: cellSize * 0.42, weight: .medium))
                .foregroundColor(.red)

        case .mine:
            Image(systemName: "asterisk")
                .font(.system(size: cellSize * 0.5, weight: .bold))
                .foregroundColor(.black)

        case .number(let count):
            Text("\(count)")
                .font(.system(size: cellSize * 0.52, weight: .bold, design: .rounded))
                .foregroundColor(colorForNumber(count))

        case .empty:
            EmptyView()
        }
    }

    /// 经典扫雷数字颜色
    private func colorForNumber(_ number: Int) -> Color {
        switch number {
        case 1: return Color(red: 0.0, green: 0.0, blue: 1.0)     // 蓝色
        case 2: return Color(red: 0.0, green: 0.5, blue: 0.0)     // 绿色
        case 3: return Color(red: 1.0, green: 0.0, blue: 0.0)     // 红色
        case 4: return Color(red: 0.0, green: 0.0, blue: 0.5)     // 深蓝
        case 5: return Color(red: 0.5, green: 0.0, blue: 0.0)     // 深红
        case 6: return Color(red: 0.0, green: 0.5, blue: 0.5)     // 青色
        case 7: return Color(red: 0.0, green: 0.0, blue: 0.0)     // 黑色
        case 8: return Color(red: 0.5, green: 0.5, blue: 0.5)     // 灰色
        default: return .primary
        }
    }
}
