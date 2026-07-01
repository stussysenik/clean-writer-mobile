import Foundation

/// The active writing experience. Stored on `Document` as a raw string so the value is
/// stable across the local store and the (future) Convex schema.
enum WritingMode: String, Codable, CaseIterable, Identifiable, Sendable {
    case standard
    case typewriter
    case code
    case song

    var id: String { rawValue }

    var label: String {
        switch self {
        case .standard: "Standard"
        case .typewriter: "Typewriter"
        case .code: "Code"
        case .song: "Song"
        }
    }

    var symbol: String {
        switch self {
        case .standard: "text.alignleft"
        case .typewriter: "text.cursor"
        case .code: "chevron.left.forwardslash.chevron.right"
        case .song: "music.note"
        }
    }
}
