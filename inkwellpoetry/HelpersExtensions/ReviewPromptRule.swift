//
//  ReviewPromptRule.swift
//  inkwellpoetry
//

import Foundation

/// When to show Apple's rating prompt: after the 3rd finished Inkwell, at most once per app version.
/// Apple also limits the prompt to 3 times a year per person, whatever we ask.
enum ReviewPromptRule {
    static let minimumCompletedPuzzles = 3

    static func shouldAsk(completedPuzzleCount: Int, lastAskedVersion: String, currentVersion: String) -> Bool {
        completedPuzzleCount >= minimumCompletedPuzzles && lastAskedVersion != currentVersion
    }
}
