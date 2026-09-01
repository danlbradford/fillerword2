import Foundation
import SwiftData

@Model
final class Run {
    var id: UUID = UUID()
    var startedAt: Date = Date()
    var endedAt: Date?
    var durationSeconds: Double = 0
    var engineType: String = "speechAnalyzer"
    var localeIdentifier: String = Locale.current.identifier
    var configVersion: String?

    @Relationship(inverse: \Session.runs)
    var session: Session?

    @Relationship(deleteRule: .cascade, inverse: \Occurrence.run)
    var occurrences: [Occurrence]?

    init(startedAt: Date = Date()) {
        self.startedAt = startedAt
    }
}
