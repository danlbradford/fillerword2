import Foundation

enum AppRoute: Hashable {
    case liveSession
    case history
    case sessionDetail(sessionID: UUID)
    case trends
}
