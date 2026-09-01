import Foundation

struct TokenNormalizer: Sendable {
    var locale: Locale = .current

    func normalize(_ raw: String) -> String {
        let lowercased = raw.lowercased(with: locale)
        var normalized = ""
        normalized.reserveCapacity(lowercased.count)

        var previousWasSpace = true
        for scalar in lowercased.unicodeScalars {
            if CharacterSet.alphanumerics.contains(scalar) {
                normalized.unicodeScalars.append(scalar)
                previousWasSpace = false
                continue
            }

            if scalar == "'" || scalar == "\u{2019}" {
                if !previousWasSpace {
                    normalized.append("'")
                }
                continue
            }

            if scalar == "-" || scalar == "\u{2011}" {
                continue
            }

            if !previousWasSpace {
                normalized.append(" ")
                previousWasSpace = true
            }
        }

        return normalized.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    func normalizedTokens(from raw: String) -> [String] {
        let normalized = normalize(raw)
        return normalized.split(separator: " ").map(String.init)
    }
}
