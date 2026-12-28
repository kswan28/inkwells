//
//  ReminderTimeTests.swift
//  inkwellpoetryTests
//

import XCTest
@testable import inkwellpoetry

final class ReminderTimeTests: XCTestCase {

    func testNoonAndMidnight() {
        XCTAssertEqual(ReminderTime.hour24(hour: 12, isAM: true), 0)
        XCTAssertEqual(ReminderTime.hour24(hour: 12, isAM: false), 12)
    }

    func testEveryOtherHour() {
        for hour in 1...11 {
            XCTAssertEqual(ReminderTime.hour24(hour: hour, isAM: true), hour)
            XCTAssertEqual(ReminderTime.hour24(hour: hour, isAM: false), hour + 12)
        }
    }

    // The day buttons run Sun, Mon, ... Sat. December 27, 2026 is a Sunday.
    func testItRingsOnTheDayThatWasPicked() {
        let calendar = Calendar(identifier: .gregorian)
        let start = calendar.date(from: DateComponents(year: 2026, month: 12, day: 26, hour: 23, minute: 59))!
        for day in 0...6 {
            let parts = ReminderTime.components(day: day, hour: 12, minute: 30, isAM: false)
            let next = calendar.nextDate(after: start, matching: parts, matchingPolicy: .nextTime)!
            let found = calendar.dateComponents([.year, .month, .day, .hour, .minute], from: next)
            let expected = calendar.date(from: DateComponents(year: 2026, month: 12, day: 27 + day, hour: 12, minute: 30))!
            XCTAssertEqual(found, calendar.dateComponents([.year, .month, .day, .hour, .minute], from: expected))
        }
    }

    // 1.0.9 set 12 PM reminders for midnight.
    func testAnOldNoonReminderIsMoved() {
        let setForMidnight = DateComponents(hour: 0, minute: 15, weekday: 3)
        XCTAssertEqual(ReminderTime.corrected(setForMidnight, id: "noon", noonIDs: ["noon"]), DateComponents(hour: 12, minute: 15, weekday: 3))
    }

    // The saved reminders can come from another device, so a 12 PM one says nothing about the rest.
    func testEveryOtherReminderStays() {
        let atNine = DateComponents(hour: 9, minute: 0, weekday: 3)
        let atMidnight = DateComponents(hour: 0, minute: 0, weekday: 3)
        let atNoon = DateComponents(hour: 12, minute: 0, weekday: 3)
        XCTAssertNil(ReminderTime.corrected(atNine, id: "nine", noonIDs: ["noon"]), "Beside a 12 PM one")
        XCTAssertNil(ReminderTime.corrected(atMidnight, id: "midnight", noonIDs: ["noon"]), "Set for midnight on purpose")
        XCTAssertNil(ReminderTime.corrected(atNoon, id: "noon", noonIDs: ["noon"]), "Already right")
        XCTAssertNil(ReminderTime.corrected(atNine, id: "noon", noonIDs: ["noon"]), "Not the old wrong hour")
        XCTAssertNil(ReminderTime.corrected(atNoon, id: "old 12 AM", noonIDs: []), "Someone may have wanted noon")
    }
}
