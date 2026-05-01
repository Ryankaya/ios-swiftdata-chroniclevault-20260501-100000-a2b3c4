import SwiftUI

enum Mood: String, Codable, CaseIterable, Identifiable {
    case elated, happy, grateful, excited, neutral, anxious, sad

    var id: String { rawValue }

    var displayName: String { rawValue.capitalized }

    var emoji: String {
        switch self {
        case .elated: return "🤩"
        case .happy: return "😊"
        case .grateful: return "🙏"
        case .excited: return "🎉"
        case .neutral: return "😐"
        case .anxious: return "😰"
        case .sad: return "😢"
        }
    }

    var color: Color {
        switch self {
        case .elated: return Color(hex: "#FFD700")
        case .happy: return Color(hex: "#4CAF50")
        case .grateful: return Color(hex: "#AB47BC")
        case .excited: return Color(hex: "#EF5350")
        case .neutral: return Color(hex: "#90A4AE")
        case .anxious: return Color(hex: "#FF7043")
        case .sad: return Color(hex: "#5C6BC0")
        }
    }

    // 0.0 (lowest) to 1.0 (highest) positivity
    var score: Double {
        switch self {
        case .elated: return 1.0
        case .happy: return 0.80
        case .grateful: return 0.75
        case .excited: return 0.70
        case .neutral: return 0.50
        case .anxious: return 0.25
        case .sad: return 0.10
        }
    }

    // Sky gradient stops for mood weather visualization
    var skyColors: [Color] {
        switch self {
        case .elated: return [Color(hex: "#FFF9C4"), Color(hex: "#FFD54F")]
        case .happy: return [Color(hex: "#E3F2FD"), Color(hex: "#64B5F6")]
        case .grateful: return [Color(hex: "#F3E5F5"), Color(hex: "#CE93D8")]
        case .excited: return [Color(hex: "#FFF3E0"), Color(hex: "#FF8A65")]
        case .neutral: return [Color(hex: "#ECEFF1"), Color(hex: "#90A4AE")]
        case .anxious: return [Color(hex: "#FBE9E7"), Color(hex: "#FF7043")]
        case .sad: return [Color(hex: "#E8EAF6"), Color(hex: "#5C6BC0")]
        }
    }
}
