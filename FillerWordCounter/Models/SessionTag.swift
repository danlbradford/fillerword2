import Foundation
import SwiftData

@Model
final class SessionTag {
    var id: UUID = UUID()
    var name: String = ""

    @Relationship(deleteRule: .nullify, inverse: \Session.tags)
    var sessions: [Session]?
}
