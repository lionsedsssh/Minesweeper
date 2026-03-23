import SwiftUI

/// 游戏顶部信息栏：地雷计数 | 重置按钮 | 计时器
struct HeaderView: View {
    @ObservedObject var viewModel: GameViewModel

    var body: some View {
        HStack(spacing: 16) {
            CounterView(value: viewModel.remainingMines, icon: "flag.fill", color: .red)

            Spacer()

            Button(action: { viewModel.newGame() }) {
                Text(faceEmoji)
                    .font(.system(size: 30))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("新游戏")

            Spacer()

            CounterView(value: viewModel.elapsedTime, icon: "clock.fill", color: .blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
    }

    private var faceEmoji: String {
        switch viewModel.board.gameState {
        case .ready, .playing: return "\u{1F642}"
        case .won: return "\u{1F60E}"
        case .lost: return "\u{1F635}"
        }
    }
}

/// 数值显示器（地雷数 / 时间）
struct CounterView: View {
    let value: Int
    let icon: String
    let color: Color

    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.system(size: 15, weight: .medium))
            Text(String(format: "%03d", max(0, min(999, value))))
                .font(.system(size: 22, weight: .bold, design: .monospaced))
                .foregroundColor(.primary)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gray.opacity(0.1))
        )
    }
}
