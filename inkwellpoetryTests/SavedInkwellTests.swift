//
//  SavedInkwellTests.swift
//  inkwellpoetryTests
//
//  A poem must come back just as it was left.
//

import XCTest
import SwiftUI
import SwiftData
@testable import inkwellpoetry

@MainActor
final class SavedInkwellTests: XCTestCase {

    private var file: URL!

    override func setUp() {
        file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + ".store")
    }

    override func tearDown() {
        for end in ["", "-shm", "-wal"] {
            try? FileManager.default.removeItem(at: URL(fileURLWithPath: file.path + end))
        }
    }

    /// Opens the saved file as a fresh launch would.
    private func open() throws -> ModelContext {
        let container = try ModelContainer(for: InkwellEntryModel.self, Reminder.self, CustomPuzzleSettingsModel.self,
                                           configurations: ModelConfiguration(url: file, cloudKitDatabase: .none))
        return ModelContext(container)
    }

    private func all(_ context: ModelContext) throws -> [InkwellEntryModel] {
        try context.fetch(FetchDescriptor<InkwellEntryModel>(sortBy: [SortDescriptor(\.date)]))
    }

    private func inkwell(daysAgo: Int = 0) -> InkwellEntryModel {
        let words = DailyInkwell.words(for: .merry, on: Date())
        return InkwellEntryModel(date: Calendar.current.date(byAdding: .day, value: -daysAgo, to: Date())!, wordList: words,
                                 tileLocations: DailyInkwell.startingPlaces(count: words.count).map {
                                     TileLocation(id: UUID(), xPercentage: $0.x, yPercentage: $0.y)
                                 },
                                 pathData: [], puzzleType: "merry ☃️")
    }

    func testMovedWordsAndMarksComeBack() throws {
        let entry = inkwell()
        let words = entry.wordList.map(\.text)
        let kinds = entry.wordList.map(\.type)
        var context = try open()
        context.insert(entry)
        try context.save()
        entry.tileLocations[3].xPercentage = 0.25
        entry.tileLocations[3].yPercentage = 0.75
        entry.isCompleted = true
        entry.isFavorite = true
        try context.save()

        context = try open()
        let saved = try XCTUnwrap(all(context).first)
        XCTAssertEqual(saved.wordList.map(\.text), words)
        XCTAssertEqual(saved.wordList.map(\.type), kinds)
        XCTAssertEqual(saved.tileLocations.count, words.count)
        XCTAssertEqual(saved.tileLocations[3].xPercentage, 0.25)
        XCTAssertEqual(saved.tileLocations[3].yPercentage, 0.75)
        XCTAssertEqual(saved.puzzleType, "merry ☃️")
        XCTAssertTrue(saved.isCompleted)
        XCTAssertTrue(saved.isFavorite)
    }

    func testDeletingOneKeepsTheOthers() throws {
        var context = try open()
        for days in 0..<3 { context.insert(inkwell(daysAgo: days)) }
        try context.save()
        context.delete(try all(context)[1])
        try context.save()

        context = try open()
        let left = try all(context).map { Calendar.current.dateComponents([.day], from: Calendar.current.startOfDay(for: $0.date), to: Calendar.current.startOfDay(for: Date())).day }
        XCTAssertEqual(left, [2, 0])
    }

    func testAReminderComesBack() throws {
        var context = try open()
        context.insert(Reminder(daysOfWeek: [0, 6], hour: 12, minute: 5, isAM: false, notificationStatus: "On", notificationScheduled: true, notificationID: "A"))
        try context.save()

        context = try open()
        let saved = try XCTUnwrap(context.fetch(FetchDescriptor<Reminder>()).first)
        XCTAssertEqual(saved.daysOfWeek, [0, 6])
        XCTAssertEqual(saved.hour, 12)
        XCTAssertEqual(saved.isAM, false)
        XCTAssertEqual(saved.notificationScheduled, true)
    }
}
