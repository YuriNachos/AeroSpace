@testable import AppBundle
import Common
import XCTest

final class JoinArgsTest: XCTestCase {
    func testEmptyArgIsQuoted() {
        // An empty argument must be serialized as '' so it isn't silently
        // dropped when the joined string round-trips through the shell lexer
        // (a bare empty string contributes nothing once joined with spaces).
        assertEquals(["echo", ""].joinArgs(), "echo ''")
        assertEquals([""].joinArgs(), "''")

        // Non-empty arguments without special characters are left untouched.
        assertEquals(["echo", "foo"].joinArgs(), "echo foo")

        // The joinArgs output round-trips through the shell lexer: the empty
        // argument lexes back to an empty word instead of disappearing.
        assertSucc(
            ["echo", ""].joinArgs().shellLexerTokens(),
            [.word(l: 1, c: 1, "echo"), .word(l: 1, c: 6, ""), .end(l: 1, c: 8)],
        )
    }
}
