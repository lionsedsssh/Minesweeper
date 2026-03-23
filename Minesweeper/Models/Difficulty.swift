import Foundation

/// 游戏难度
enum Difficulty: String, CaseIterable, Identifiable {
    case beginner = "初级"
    case intermediate = "中级"
    case expert = "高级"

    var id: String { rawValue }

    var rows: Int {
        switch self {
        case .beginner: return 9
        case .intermediate: return 16
        case .expert: return 16
        }
    }

    var cols: Int {
        switch self {
        case .beginner: return 9
        case .intermediate: return 16
        case .expert: return 30
        }
    }

    var mines: Int {
        switch self {
        case .beginner: return 10
        case .intermediate: return 40
        case .expert: return 99
        }
    }
}
