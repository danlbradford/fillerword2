import XCTest
@testable import FillerWordCounter

final class TokenNormalizerTests: XCTestCase {
    func testNormalizeLowercasesAndStripsPunctuation() {
        let normalizer = TokenNormalizer(locale: Locale(identifier: "en_US"))
        let normalized = normalizer.normalize("Um, LIKE... You know?")
        XCTAssertEqual(normalized, "um like you know")
    }

    func testNormalizeKeepsApostrophesInsideWords() {
        let normalizer = TokenNormalizer(locale: Locale(identifier: "en_US"))
        let normalized = normalizer.normalize("I'm y'all 'cause")
        XCTAssertEqual(normalized, "i'm y'all cause")
    }

    func testNormalizeRemovesHyphensWithoutSplitting() {
        let normalizer = TokenNormalizer(locale: Locale(identifier: "en_US"))
        let normalized = normalizer.normalize("uh-oh re-enter")
        XCTAssertEqual(normalized, "uhoh reenter")
    }

    func testNormalizedTokensSplitsOnWhitespace() {
        let normalizer = TokenNormalizer(locale: Locale(identifier: "en_US"))
        let tokens = normalizer.normalizedTokens(from: "um   uh\nlike")
        XCTAssertEqual(tokens, ["um", "uh", "like"])
    }
}
