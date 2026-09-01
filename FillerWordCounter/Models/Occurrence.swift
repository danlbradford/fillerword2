import Foundation
import SwiftData

@Model
final class Occurrence {
    var id: UUID = UUID()
    var fillerText: String = ""
    var startOffsetSeconds: Double = 0
    var endOffsetSeconds: Double = 0
    var confidence: Double?
    var createdAt: Date = Date()

    @Relationship(inverse: \Session.occurrences)
    var session: Session?

    @Relationship(inverse: \Run.occurrences)
    var run: Run?

    @Relationship(deleteRule: .nullify, inverse: \Filler.occurrences)
    var filler: Filler?
}
