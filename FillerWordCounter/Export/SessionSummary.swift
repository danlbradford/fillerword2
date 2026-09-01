import Foundation

struct SessionSummary: Sendable {
    var sessionDate: Date
    var durationSeconds: Double
    var totalFillers: Int
    var fillerPerMinute: Double
    var topFillers: [FillerCount]
    var localeIdentifier: String
    var sessionName: String?
}
