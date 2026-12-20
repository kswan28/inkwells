//
//  ReviewPromptRuleTests.swift
//  inkwellpoetryTests
//
//  The rating prompt shows after the 3rd finished Inkwell, at most once per version.
//

import XCTest
@testable import inkwellpoetry

final class ReviewPromptRuleTests: XCTestCase {

    func testNotBeforeThirdPuzzle() {
        XCTAssertFalse(ReviewPromptRule.shouldAsk(completedPuzzleCount: 1, lastAskedVersion: "", currentVersion: "1.0.9"))
        XCTAssertFalse(ReviewPromptRule.shouldAsk(completedPuzzleCount: 2, lastAskedVersion: "", currentVersion: "1.0.9"))
    }

    func testAsksOnThirdPuzzle() {
        XCTAssertTrue(ReviewPromptRule.shouldAsk(completedPuzzleCount: 3, lastAskedVersion: "", currentVersion: "1.0.9"))
    }

    func testOncePerVersion() {
        XCTAssertFalse(ReviewPromptRule.shouldAsk(completedPuzzleCount: 4, lastAskedVersion: "1.0.9", currentVersion: "1.0.9"))
        XCTAssertFalse(ReviewPromptRule.shouldAsk(completedPuzzleCount: 50, lastAskedVersion: "1.0.9", currentVersion: "1.0.9"))
    }

    func testAsksAgainAfterAnUpdate() {
        XCTAssertTrue(ReviewPromptRule.shouldAsk(completedPuzzleCount: 10, lastAskedVersion: "1.0.9", currentVersion: "1.1.0"))
    }
}
