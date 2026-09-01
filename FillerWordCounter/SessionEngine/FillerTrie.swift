import Foundation

struct FillerTrie: Sendable {
    private(set) var nodes: [FillerTrieNode] = [FillerTrieNode()]
    private(set) var maxDepth: Int = 0

    mutating func insert(tokens: [String], phrase: String) {
        guard !tokens.isEmpty else {
            return
        }

        var currentIndex = 0
        for token in tokens {
            if let nextIndex = nodes[currentIndex].children[token] {
                currentIndex = nextIndex
            } else {
                nodes.append(FillerTrieNode())
                let newIndex = nodes.count - 1
                nodes[currentIndex].children[token] = newIndex
                currentIndex = newIndex
            }
        }

        nodes[currentIndex].terminalPhrase = phrase
        if tokens.count > maxDepth {
            maxDepth = tokens.count
        }
    }

    func longestMatch(in tokens: [TokenSample], startIndex: Int) -> (phrase: String, length: Int)? {
        var nodeIndex = 0
        var longestPhrase: String?
        var longestLength = 0

        var index = startIndex
        while index < tokens.count {
            let token = tokens[index].text
            guard let nextIndex = nodes[nodeIndex].children[token] else {
                break
            }
            nodeIndex = nextIndex
            let length = index - startIndex + 1
            if let phrase = nodes[nodeIndex].terminalPhrase {
                longestPhrase = phrase
                longestLength = length
            }
            index += 1
        }

        guard let phrase = longestPhrase else {
            return nil
        }
        return (phrase, longestLength)
    }
}
