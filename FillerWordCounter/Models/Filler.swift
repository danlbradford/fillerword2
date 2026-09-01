import Foundation
import SwiftData

@Model
final class Filler {
    var id: UUID = UUID()
    var phrase: String = ""
    var isAmbiguous: Bool = false
    var isEnabled: Bool = true
    var isCustom: Bool = false
    var createdAt: Date = Date()

    @Relationship(deleteRule: .nullify, inverse: \Occurrence.filler)
    var occurrences: [Occurrence]?
}
