//
//  WordListTests.swift
//  inkwellpoetryTests
//
//  The daily words: right mix, always "I" and "is", same for everyone, kid-friendly.
//

import XCTest
@testable import inkwellpoetry

final class WordListTests: XCTestCase {

    private func words(_ theme: PuzzleTheme, seed: Int) -> [Word] {
        var generator = SeededRandomNumberGenerator(seed: seed)
        return WordList.dailyWords(for: theme, using: &generator)
    }

    func testDailyMixIs19Tiles() {
        for theme in PuzzleTheme.all {
            let list = words(theme, seed: 20261220)
            XCTAssertEqual(list.count, 19, theme.id)
            let counts = Dictionary(grouping: list, by: \.type).mapValues(\.count)
            XCTAssertEqual(counts[.common], 5, theme.id)
            XCTAssertEqual(counts[.noun], 4, theme.id)
            XCTAssertEqual(counts[.verb], 2, theme.id)
            XCTAssertEqual(counts[.adjective], 2, theme.id)
            XCTAssertEqual(counts[.suffix], 2, theme.id)
            XCTAssertEqual(counts[.adverb], 2, theme.id)
            XCTAssertEqual(counts[.preposition], 2, theme.id)
        }
    }

    func testAlwaysIncludesIAndIs() {
        for theme in PuzzleTheme.all {
            for seed in 0..<200 {
                let texts = words(theme, seed: seed * 7919).map(\.text)
                XCTAssertTrue(texts.contains("I"), "\(theme.id) seed \(seed)")
                XCTAssertTrue(texts.contains("is"), "\(theme.id) seed \(seed)")
            }
        }
    }

    // Everyone gets the same words on the same day.
    func testSameSeedSameWords() {
        for theme in PuzzleTheme.all {
            XCTAssertEqual(words(theme, seed: 42).map(\.text), words(theme, seed: 42).map(\.text), theme.id)
        }
    }

    func testNoRepeatedWordsInADay() {
        for theme in PuzzleTheme.all {
            for seed in 0..<50 {
                let list = words(theme, seed: seed)
                for type in [WordType.noun, .verb, .adjective, .adverb] {
                    let texts = list.filter { $0.type == type }.map(\.text)
                    XCTAssertEqual(Set(texts).count, texts.count, "\(theme.id) \(type) seed \(seed)")
                }
            }
        }
    }

    func testEveryThemeHasEnoughWords() {
        for theme in PuzzleTheme.all {
            XCTAssertGreaterThanOrEqual(theme.nouns.count, 20, theme.id)
            XCTAssertGreaterThanOrEqual(theme.verbs.count, 20, theme.id)
            XCTAssertGreaterThanOrEqual(theme.adjectives.count, 20, theme.id)
            XCTAssertGreaterThanOrEqual(theme.adverbs.count, 20, theme.id)
        }
    }

    // A word listed twice could show up twice in one day.
    func testNoDuplicatesInAList() {
        for list in allLists() {
            let repeated = Dictionary(grouping: list, by: { $0 }).filter { $0.value.count > 1 }.keys
            XCTAssertTrue(repeated.isEmpty, "listed twice: \(repeated.sorted())")
        }
    }

    func testNoBlankWords() {
        for list in allLists() {
            for word in list {
                XCTAssertFalse(word.trimmingCharacters(in: .whitespaces).isEmpty)
                XCTAssertEqual(word, word.trimmingCharacters(in: .whitespaces), "'\(word)'")
            }
        }
    }

    // Inkwells is for all ages. Add to this list rather than removing from it.
    func testKidFriendlyWords() {
        let blocked: Set<String> = [
            "acid", "battered", "bleed", "blood", "bloodstain", "burial", "caress", "champagne",
            "cruel", "cruelly", "cruelty", "deadly", "death", "destruction", "devastate",
            "drown", "dying", "exorcise", "fight", "kill", "leer", "mate", "mistress", "obliterate",
            "oriental", "poison", "prey", "punch", "rosé", "savage", "scarred", "sexy", "stalk",
            "stalking", "sultry", "sword", "thrust", "toxic", "vigilante", "violence", "war",
            "warlike", "weapon", "wine", "beer", "drunk", "gun", "knife", "murder", "hate", "stupid",
            "writhe",
        ]
        for list in allLists() {
            for word in list {
                XCTAssertFalse(blocked.contains(word.lowercased()), "'\(word)' is not kid-friendly")
            }
        }
    }

    private func allLists() -> [[String]] {
        PuzzleTheme.all.flatMap { [$0.nouns, $0.verbs, $0.adjectives, $0.adverbs] }
            + [WordList.common, WordList.suffixes, WordList.prepositions]
    }
}
