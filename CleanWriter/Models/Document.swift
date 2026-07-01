import Foundation
import SwiftData

/// Local source of truth for a single document. `id` is a stable UUID used as the
/// cross-platform key shared with the Convex `documents` table (sync added in Phase 4).
@Model
final class Document {
    /// Stable cross-platform identity. Unique within the local store.
    @Attribute(.unique) var id: UUID
    var title: String
    var body: String
    /// Backing storage for `mode`; see the computed `mode` accessor.
    var modeRaw: String
    var createdAt: Date
    var updatedAt: Date
    /// Soft-delete tombstone; non-nil rows are hidden and (later) propagated to Convex.
    var deletedAt: Date?
    /// Convex document id once the row has been synced; nil until first push.
    var convexId: String?
    /// True when local edits have not yet been pushed to Convex.
    var dirty: Bool

    init(
        id: UUID = UUID(),
        title: String = "",
        body: String = "",
        mode: WritingMode = .standard,
        createdAt: Date = .now,
        updatedAt: Date = .now,
        deletedAt: Date? = nil,
        convexId: String? = nil,
        dirty: Bool = true
    ) {
        self.id = id
        self.title = title
        self.body = body
        self.modeRaw = mode.rawValue
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.deletedAt = deletedAt
        self.convexId = convexId
        self.dirty = dirty
    }

    var mode: WritingMode {
        get { WritingMode(rawValue: modeRaw) ?? .standard }
        set { modeRaw = newValue.rawValue }
    }

    /// Title for lists: the explicit title, else the first non-empty line of the body.
    var displayTitle: String {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmed.isEmpty { return trimmed }
        let firstLine = body
            .split(separator: "\n", omittingEmptySubsequences: true)
            .first
            .map(String.init)?
            .trimmingCharacters(in: .whitespaces)
        let candidate = firstLine ?? ""
        return candidate.isEmpty ? "Untitled" : String(candidate.prefix(80))
    }

    /// Marks the document as edited: bumps `updatedAt` and flags it for sync.
    func touch(now: Date = .now) {
        updatedAt = now
        dirty = true
    }
}
