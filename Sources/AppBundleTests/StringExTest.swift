@testable import AppBundle
import Common
import XCTest

final class StringExTest: XCTestCase {
    // Regression: the seed (first) element must count toward the length budget, so the joined and
    // truncated result never exceeds the stated `length`. Before the fix, `remainingLen` started at
    // `maxLength` and the seed was added for free, so this case returned "seed, a, b, c" (13 chars).
    func testJoinTruncatingCountsSeedTowardLength() {
        let actual = ["seed", "a", "b", "c"].joinTruncating(separator: ", ", length: 10)

        assertTrue(actual.count <= 10)
        assertEquals(actual, "seed, a, …")
    }

    func testJoinTruncatingNeverExceedsLength() {
        // A grab-bag of joins (some truncate, some don't) — every result must stay within `length`.
        // The first element is preserved in full (as always), so these cases keep the seed within budget,
        // which is the contract the only caller (tray menu, length 25) relies on.
        let cases: [(items: [String], separator: String, length: Int)] = [
            (["seed", "a", "b", "c"], ", ", 10),
            (["a", "b", "c"], ", ", 5),
            (["Visual Studio Code", "Slack", "Firefox"], ", ", 25),
            (["ab", "cd", "ef"], ", ", 7),
            (["x", "y", "z", "w"], "-", 4),
            (["longlonglong", "x"], " | ", 14),
            (["a", "b"], ", ", 100),
        ]
        for (items, separator, length) in cases {
            let actual = items.joinTruncating(separator: separator, length: length)
            assertEquals(
                actual.count <= length, true,
                additionalMsg: "items=\(items) separator=\(separator.debugDescription) length=\(length) -> \(actual.count) chars: \(actual.debugDescription)",
            )
        }
    }

    func testJoinTruncatingNoTruncationWhenWithinBudget() {
        // When the plain join already fits, the result must equal `joined(separator:)` verbatim
        // (no trailing marker) — i.e. existing in-budget callers are unchanged.
        let items = ["Safari", "Mail", "Notes"]
        let separator = ", "
        assertEquals(items.joinTruncating(separator: separator, length: 25), items.joined(separator: separator))
        assertEquals(items.joinTruncating(separator: separator, length: 100), items.joined(separator: separator))
    }

    func testJoinTruncatingAppendsTrailingOnTruncation() {
        // When truncation happens, the result ends with the trailing marker (default "…") and still
        // respects the length budget.
        let actual = ["aaa", "bbb", "ccc"].joinTruncating(separator: ",", length: 8)
        assertTrue(actual.hasSuffix("…"))
        assertTrue(actual.count <= 8)
    }

    func testJoinTruncatingEmpty() {
        assertEquals([String]().joinTruncating(separator: ", ", length: 10), "")
    }

    func testJoinTruncatingCustomTrailing() {
        let actual = ["seed", "a", "b", "c"].joinTruncating(separator: ", ", length: 9, trailing: "...")
        assertTrue(actual.count <= 9)
        assertTrue(actual.hasSuffix("..."))
    }

    func testJoinTruncatingExactFitHasNoTrailing() {
        // When the plain join fits exactly within `length`, the trailing marker must not be appended.
        assertEquals(["ab", "cd"].joinTruncating(separator: ", ", length: 6), "ab, cd")
    }

    func testJoinTruncatingOmitsTrailingWhenNoRoom() {
        // If the seed already fills the budget, there is no room for the trailing marker — it is omitted
        // (never appended on top of an already-full result), so the result still stays within `length`.
        let actual = ["abcdef", "x"].joinTruncating(separator: ", ", length: 6)
        assertEquals(actual, "abcdef")
        assertFalse(actual.hasSuffix("…"))
    }

    func testJoinTruncatingPreservesSeedIntact() {
        // A single in-budget element is returned verbatim.
        assertEquals(["only"].joinTruncating(separator: ", ", length: 10), "only")
        // The seed is always preserved in full: if it alone exceeds `length`, it is returned as-is.
        // (Documented boundary — the helper truncates the join, not the first element.)
        assertEquals(["verylongseed"].joinTruncating(separator: ", ", length: 5), "verylongseed")
    }
}
