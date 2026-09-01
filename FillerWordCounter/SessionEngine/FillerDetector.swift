import Foundation

actor FillerDetector {
    private let normalizer: TokenNormalizer
    private var trie: FillerTrie
    private var stabilityWindowSeconds: Double

    private var committedTokenIDs: Set<String> = []
    private var committedCounts: [String: Int] = [:]
    private var committedTail: [TokenSample] = []

    init(
        phrases: [String],
        normalizer: TokenNormalizer = TokenNormalizer(),
        stabilityWindowSeconds: Double = 0.8
    ) {
        self.normalizer = normalizer
        self.stabilityWindowSeconds = stabilityWindowSeconds
        var trie = FillerTrie()
        for phrase in phrases {
            let tokens = normalizer.normalizedTokens(from: phrase)
            trie.insert(tokens: tokens, phrase: normalizer.normalize(phrase))
        }
        self.trie = trie
    }

    func updateVocabulary(phrases: [String]) {
        var trie = FillerTrie()
        for phrase in phrases {
            let tokens = normalizer.normalizedTokens(from: phrase)
            trie.insert(tokens: tokens, phrase: normalizer.normalize(phrase))
        }
        self.trie = trie
        resetCounts()
    }

    func updateStabilityWindow(seconds: Double) {
        stabilityWindowSeconds = seconds
    }

    func update(tokens: [TokenSample], nowSeconds: Double) -> [String: Int] {
        let normalizedTokens = normalizeTokens(tokens)
        let cutoff = nowSeconds - stabilityWindowSeconds

        let stableTokens = normalizedTokens.filter { $0.endOffsetSeconds <= cutoff }
        let volatileTokens = normalizedTokens.filter { $0.endOffsetSeconds > cutoff }

        commitStableTokens(stableTokens)
        let volatileCounts = countVolatileMatches(volatileTokens)

        return mergeCounts(committedCounts, volatileCounts)
    }

    private func normalizeTokens(_ tokens: [TokenSample]) -> [TokenSample] {
        tokens.compactMap { token in
            let normalized = normalizer.normalize(token.text)
            guard !normalized.isEmpty else {
                return nil
            }
            return TokenSample(
                id: token.id,
                text: normalized,
                startOffsetSeconds: token.startOffsetSeconds,
                endOffsetSeconds: token.endOffsetSeconds
            )
        }
    }

    private func commitStableTokens(_ stableTokens: [TokenSample]) {
        guard !stableTokens.isEmpty else {
            committedTail = []
            return
        }

        let newStableTokens = stableTokens.filter { !committedTokenIDs.contains($0.id) }
        if !newStableTokens.isEmpty {
            let combinedTokens = committedTail + newStableTokens
            let newStableIDs = Set(newStableTokens.map { $0.id })
            let matches = findMatches(in: combinedTokens)
            for match in matches {
                let endIndex = match.startIndex + match.length - 1
                let endID = combinedTokens[endIndex].id
                if newStableIDs.contains(endID) {
                    committedCounts[match.phrase, default: 0] += 1
                }
            }
            committedTokenIDs.formUnion(newStableTokens.map { $0.id })
        }

        committedTail = tailTokens(from: stableTokens)
    }

    private func countVolatileMatches(_ volatileTokens: [TokenSample]) -> [String: Int] {
        guard !volatileTokens.isEmpty else {
            return [:]
        }

        let combinedTokens = committedTail + volatileTokens
        let volatileIDs = Set(volatileTokens.map { $0.id })
        let matches = findMatches(in: combinedTokens)
        var counts: [String: Int] = [:]

        for match in matches {
            let endIndex = match.startIndex + match.length - 1
            let endID = combinedTokens[endIndex].id
            if volatileIDs.contains(endID) {
                counts[match.phrase, default: 0] += 1
            }
        }

        return counts
    }

    private func findMatches(in tokens: [TokenSample]) -> [(phrase: String, startIndex: Int, length: Int)] {
        guard !tokens.isEmpty else {
            return []
        }

        var matches: [(phrase: String, startIndex: Int, length: Int)] = []
        var index = 0
        while index < tokens.count {
            if let match = trie.longestMatch(in: tokens, startIndex: index) {
                matches.append((match.phrase, index, match.length))
                index += match.length
            } else {
                index += 1
            }
        }
        return matches
    }

    private func tailTokens(from tokens: [TokenSample]) -> [TokenSample] {
        let depth = max(trie.maxDepth - 1, 0)
        guard depth > 0, tokens.count > depth else {
            return depth == 0 ? [] : tokens
        }
        return Array(tokens.suffix(depth))
    }

    private func mergeCounts(_ base: [String: Int], _ overlay: [String: Int]) -> [String: Int] {
        var merged = base
        for (key, value) in overlay {
            merged[key, default: 0] += value
        }
        return merged
    }

    private func resetCounts() {
        committedTokenIDs.removeAll()
        committedCounts.removeAll()
        committedTail.removeAll()
    }
}
