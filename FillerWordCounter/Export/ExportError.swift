import Foundation

enum ExportError: Error, Sendable, Equatable {
    case renderFailed
    case fileWriteFailed
}
