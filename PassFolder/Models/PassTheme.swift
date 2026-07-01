import SwiftUI

enum PassTheme: String, CaseIterable, Codable, Identifiable {
    case ocean
    case fern
    case graphite
    case berry
    case ember

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .ocean: "Ocean"
        case .fern: "Fern"
        case .graphite: "Graphite"
        case .berry: "Berry"
        case .ember: "Ember"
        }
    }

    var foregroundColor: Color {
        switch self {
        case .ember:
            Color.black.opacity(0.82)
        default:
            .white
        }
    }

    var accentColor: Color {
        switch self {
        case .ocean: Color.cyan
        case .fern: Color.mint
        case .graphite: Color.gray
        case .berry: Color.pink
        case .ember: Color.yellow
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .ocean:
            LinearGradient(
                colors: [Color(red: 0.07, green: 0.22, blue: 0.39), Color(red: 0.0, green: 0.47, blue: 0.67)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .fern:
            LinearGradient(
                colors: [Color(red: 0.08, green: 0.26, blue: 0.18), Color(red: 0.18, green: 0.55, blue: 0.35)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .graphite:
            LinearGradient(
                colors: [Color(red: 0.12, green: 0.13, blue: 0.15), Color(red: 0.36, green: 0.38, blue: 0.43)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .berry:
            LinearGradient(
                colors: [Color(red: 0.36, green: 0.08, blue: 0.26), Color(red: 0.73, green: 0.14, blue: 0.38)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        case .ember:
            LinearGradient(
                colors: [Color(red: 1.0, green: 0.70, blue: 0.25), Color(red: 1.0, green: 0.38, blue: 0.24)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        }
    }
}
