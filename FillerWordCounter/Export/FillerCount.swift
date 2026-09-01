import Foundation

struct FillerCount: Identifiable, Sendable {
    var phrase: String
    var count: Int

    var id: String {
        phrase
    }
}
