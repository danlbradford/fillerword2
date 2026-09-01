import Foundation

enum SessionEngineError: Error, Sendable, Equatable {
    case permissionDenied
    case invalidTransition(from: SessionPhase, to: SessionPhase)
    case interrupted
    case routeChanged
    case engineFailure(reason: String)

    var code: String {
        switch self {
        case .permissionDenied:
            "permission_denied"
        case .invalidTransition:
            "invalid_transition"
        case .interrupted:
            "interruption"
        case .routeChanged:
            "route_change"
        case .engineFailure:
            "engine_failure"
        }
    }

    var userMessage: String {
        switch self {
        case .permissionDenied:
            "Microphone or speech recognition permission denied."
        case .invalidTransition:
            "The session state changed unexpectedly."
        case .interrupted:
            "Session paused due to an interruption."
        case .routeChanged:
            "Audio route changed. Session paused."
        case .engineFailure:
            "Session failed. Please try again."
        }
    }
}
