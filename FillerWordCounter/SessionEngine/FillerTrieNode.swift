import Foundation

struct FillerTrieNode: Sendable {
    var children: [String: Int] = [:]
    var terminalPhrase: String?
}
