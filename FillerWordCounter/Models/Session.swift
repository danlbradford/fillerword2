import Foundation
import SwiftData

@Model
final class Session {
    var id: UUID = UUID()
    var startedAt: Date = Date()
    var endedAt: Date?
    var durationSeconds: Double = 0
    var localeIdentifier: String = Locale.current.identifier
    var totalFillers: Int = 0
    var fillerPerMinute: Double = 0
    var topFillerName: String?
    var averageConfidence: Double?
    var qualityFlag: String?
    var transcriptText: String?

    @Relationship(deleteRule: .cascade, inverse: \Run.session)
    var runs: [Run]?

    @Relationship(deleteRule: .cascade, inverse: \Occurrence.session)
    var occurrences: [Occurrence]?

    @Relationship(deleteRule: .nullify, inverse: \SessionTag.sessions)
    var tags: [SessionTag]?

    var isDemo: Bool = false
    var name: String?
    var createdAt: Date = Date()
    var updatedAt: Date = Date()

    init(startedAt: Date = Date()) {
        self.startedAt = startedAt
    }
}
