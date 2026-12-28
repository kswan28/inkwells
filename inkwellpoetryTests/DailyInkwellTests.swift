//
//  DailyInkwellTests.swift
//  inkwellpoetryTests
//

import XCTest
@testable import inkwellpoetry

final class DailyInkwellTests: XCTestCase {

    private let utc = TimeZone(identifier: "UTC")!

    private func date(_ year: Int, _ month: Int, _ day: Int, hour: Int = 12, zone: TimeZone? = nil) -> Date {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = zone ?? utc
        return calendar.date(from: DateComponents(year: year, month: month, day: day, hour: hour))!
    }

    // 1.0.9 made its number from the date written as "20261225". It must stay the same,
    // or changing the style of an older Inkwell would bring other words than that day had.
    func testTheNumberIsTheOneFromOlderVersions() {
        let old = "20261225".utf8.reduce(0) { ($0 << 8) | Int($1) }
        XCTAssertEqual(DailyInkwell.seed(for: date(2026, 12, 25), timeZone: utc), old)
        let early = "20270105".utf8.reduce(0) { ($0 << 8) | Int($1) }
        XCTAssertEqual(DailyInkwell.seed(for: date(2027, 1, 5), timeZone: utc), early)
    }

    func testTheWordsStayTheSameAllDay() {
        for name in ["America/Los_Angeles", "Asia/Tokyo", "Asia/Riyadh"] {
            let zone = TimeZone(identifier: name)!
            let morning = DailyInkwell.words(for: .classic, on: date(2026, 12, 31, hour: 0, zone: zone), timeZone: zone)
            let night = DailyInkwell.words(for: .classic, on: date(2026, 12, 31, hour: 23, zone: zone), timeZone: zone)
            XCTAssertEqual(morning.map(\.text), night.map(\.text), name)
        }
    }

    func testEveryDayOfAYearHasItsOwnWords() {
        var seen = Set<String>()
        for offset in 0..<365 {
            let day = date(2027, 1, 1).addingTimeInterval(Double(offset) * 86_400)
            let words = DailyInkwell.words(for: .classic, on: day, timeZone: utc)
            XCTAssertEqual(words.count, 19)
            seen.insert(words.map(\.text).joined(separator: " "))
        }
        XCTAssertEqual(seen.count, 365)
    }

    func testAStyleOutOfSeasonStartsAsClassic() {
        XCTAssertEqual(DailyInkwell.startingStyle(saved: "merry ☃️", on: date(2026, 12, 25)), "merry ☃️")
        XCTAssertEqual(DailyInkwell.startingStyle(saved: "merry ☃️", on: date(2027, 1, 2)), "classic 🎲")
        XCTAssertEqual(DailyInkwell.startingStyle(saved: "swifty 😻", on: date(2027, 1, 2)), "swifty 😻")
        XCTAssertEqual(DailyInkwell.startingStyle(saved: nil, on: date(2027, 1, 2)), "classic 🎲")
    }

    func testEveryWordStartsOnThePageInAPlaceOfItsOwn() {
        let places = DailyInkwell.startingPlaces(count: 19)
        XCTAssertEqual(places.count, 19)
        XCTAssertEqual(Set(places.map { "\($0.x) \($0.y)" }).count, 19)
        for place in places {
            XCTAssertTrue((0.05...0.95).contains(place.x) && (0.05...0.95).contains(place.y), "\(place)")
        }
    }
}
