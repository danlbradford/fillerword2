import Foundation

enum SessionPhase: String, Codable, Sendable {
    case idle
    case requestingPermissions
    case ready
    case listening
    case paused
    case finalizing
    case error
}
