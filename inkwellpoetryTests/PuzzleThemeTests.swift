//
//  PuzzleThemeTests.swift
//  inkwellpoetryTests
//
//  Seasonal styles: dates, the 3 style buttons, and saved ids.
//

import XCTest
@testable import inkwellpoetry

final class PuzzleThemeTests: XCTestCase {

    private func date(_ year: Int, _ month: Int, _ day: Int) -> Date {
        Calendar.current.date(from: DateComponents(year: year, month: month, day: day, hour: 12))!
    }

    // Every day of the year has exactly one seasonal style (no gaps, no overlaps).
    func testEveryDayHasExactlyOneSeason() {
        for year in [2027, 2028] { // 2028 is a leap year
            var day = date(year, 1, 1)
            while Calendar.current.component(.year, from: day) == year {
                let inSeason = PuzzleTheme.all.filter { $0.season?.contains(day) == true }
                XCTAssertEqual(inSeason.count, 1, "\(day) is in \(inSeason.map(\.id))")
                day = Calendar.current.date(byAdding: .day, value: 1, to: day)!
            }
        }
    }

    func testCalendar() {
        let expected: [(Int, Int, String)] = [
            (1, 1, "winter ❄️"), (2, 7, "winter ❄️"),
            (2, 8, "love 💌"), (2, 28, "love 💌"),
            (3, 1, "nature 🌳"), (5, 31, "nature 🌳"),
            (6, 1, "summer ☀️"), (8, 31, "summer ☀️"),
            (9, 1, "autumn 🍂"), (9, 30, "autumn 🍂"),
            (10, 1, "spooky 👻"), (10, 31, "spooky 👻"),
            (11, 1, "grateful 🥧"), (11, 30, "grateful 🥧"),
            (12, 1, "merry ☃️"), (12, 31, "merry ☃️"),
        ]
        for (month, day, id) in expected {
            XCTAssertEqual(PuzzleTheme.seasonal(on: date(2027, month, day))?.id, id, "\(month)/\(day)")
        }
        XCTAssertEqual(PuzzleTheme.seasonal(on: date(2028, 2, 29))?.id, "love 💌")
    }

    func testSeasonCanWrapPastNewYear() {
        let holidays = SeasonDates(startMonth: 12, startDay: 15, endMonth: 1, endDay: 6)
        XCTAssertTrue(holidays.contains(date(2027, 12, 15)))
        XCTAssertTrue(holidays.contains(date(2027, 12, 31)))
        XCTAssertTrue(holidays.contains(date(2028, 1, 6)))
        XCTAssertFalse(holidays.contains(date(2028, 1, 7)))
        XCTAssertFalse(holidays.contains(date(2027, 12, 14)))
    }

    func testClassicAndSwiftyAreYearRound() {
        for month in 1...12 {
            XCTAssertTrue(PuzzleTheme.classic.isInSeason(on: date(2027, month, 15)))
            XCTAssertTrue(PuzzleTheme.swifty.isInSeason(on: date(2027, month, 15)))
        }
    }

    func testButtonsAreClassicSeasonSwifty() {
        let buttons = PuzzleTheme.buttons(keeping: "classic 🎲", on: date(2027, 7, 4)).map(\.id)
        XCTAssertEqual(buttons, ["classic 🎲", "summer ☀️", "swifty 😻"])
    }

    // An old entry keeps its out-of-season style in the middle slot, so the box never needs a 4th button.
    func testOutOfSeasonEntryKeepsItsStyle() {
        let buttons = PuzzleTheme.buttons(keeping: "spooky 👻", on: date(2027, 12, 20)).map(\.id)
        XCTAssertEqual(buttons, ["classic 🎲", "spooky 👻", "swifty 😻"])
    }

    func testAlwaysThreeButtons() {
        for theme in PuzzleTheme.all {
            for month in 1...12 {
                XCTAssertEqual(PuzzleTheme.buttons(keeping: theme.id, on: date(2027, month, 10)).count, 3)
            }
        }
    }

    func testUnknownIdFallsBackToClassic() {
        XCTAssertEqual(PuzzleTheme.theme(for: "nonsense").id, "classic 🎲")
        XCTAssertEqual(PuzzleTheme.theme(for: "").id, "classic 🎲")
    }

    // Saved entries and settings use these exact ids, so they must never change.
    func testSavedIdsStillExist() {
        for id in ["classic 🎲", "swifty 😻", "nature 🌳", "spooky 👻", "merry ☃️"] {
            XCTAssertEqual(PuzzleTheme.theme(for: id).id, id)
        }
    }

    // ArchiveView and InkspillBackground2 read the emoji from the end of the id.
    func testIdsAreUniqueAndEndInSpaceEmoji() {
        let ids = PuzzleTheme.all.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count)
        for theme in PuzzleTheme.all {
            XCTAssertEqual(theme.id.suffix(2).first, " ", theme.id)
            XCTAssertTrue(theme.title.hasSuffix(String(theme.id.suffix(1))), theme.title)
        }
    }
}
