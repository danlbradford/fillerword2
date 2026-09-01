import Foundation
import SwiftData

@Model
final class UserSettings {
    var id: UUID = UUID()
    var saveTranscripts: Bool = false
    var retentionDays: Int = 30
    var enableSharing: Bool = true
    var includeTranscriptInExports: Bool = false
    var sensitivityLevel: String = "standard"
    var distractionLockEnabled: Bool = false
    var lastAmbiguousPromptAt: Date?
    var lastReviewPromptAt: Date?
}
