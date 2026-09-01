import XCTest
@testable import FillerWordCounter

final class FillerDetectorTests: XCTestCase {
    func testLongestMatchPrefersMultiWordPhrase() async {
        let detector = FillerDetector(
            phrases: ["you", "you know"],
            normalizer: TokenNormalizer(locale: Locale(identifier: "en_US")),
            stabilityWindowSeconds: 0
        )

        let tokens = [
            makeToken(id: "1", text: "You", start: 0, end: 0.2),
            makeToken(id: "2", text: "know", start: 0.2, end: 0.4),
        ]

        let counts = await detector.update(tokens: tokens, nowSeconds: 10)
        XCTAssertEqual(counts["you know"], 1)
        XCTAssertNil(counts["you"])
    }

    func testNonOverlappingMatchesCountSeparately() async {
        let detector = FillerDetector(
            phrases: ["you know"],
            normalizer: TokenNormalizer(locale: Locale(identifier: "en_US")),
            stabilityWindowSeconds: 0
        )

        let tokens = [
            makeToken(id: "1", text: "you", start: 0, end: 0.2),
            makeToken(id: "2", text: "know", start: 0.2, end: 0.4),
            makeToken(id: "3", text: "you", start: 1.0, end: 1.2),
            makeToken(id: "4", text: "know", start: 1.2, end: 1.4),
        ]

        let counts = await detector.update(tokens: tokens, nowSeconds: 10)
        XCTAssertEqual(counts["you know"], 2)
    }

    func testStabilityWindowDoesNotDoubleCount() async {
        let detector = FillerDetector(
            phrases: ["um"],
            normalizer: TokenNormalizer(locale: Locale(identifier: "en_US")),
            stabilityWindowSeconds: 1.0
        )

        let tokens = [
            makeToken(id: "stable", text: "um", start: 0.0, end: 3.0),
            makeToken(id: "volatile", text: "um", start: 0.0, end: 4.5),
        ]

        let firstCounts = await detector.update(tokens: tokens, nowSeconds: 5.0)
        XCTAssertEqual(firstCounts["um"], 2)

        let secondCounts = await detector.update(tokens: tokens, nowSeconds: 6.0)
        XCTAssertEqual(secondCounts["um"], 2)
    }

    private func makeToken(id: String, text: String, start: Double, end: Double) -> TokenSample {
        TokenSample(id: id, text: text, startOffsetSeconds: start, endOffsetSeconds: end)
    }
}
