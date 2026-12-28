//
//  DailyInkwell.swift
//  inkwellpoetry
//
//  Which day an Inkwell belongs to, and the words and places it starts with.
//

import Foundation

enum DailyInkwell {
    /// The number that picks a day's words, so everyone gets the same ones that day.
    /// It always uses the usual calendar and digits: phones set to Arabic digits or the
    /// Thai calendar would otherwise get a number that doesn't work, or other words.
    static func seed(for date: Date, timeZone: TimeZone = .current) -> Int {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        let day = calendar.dateComponents([.year, .month, .day], from: date)
        let digits = String((day.year ?? 0) * 10_000 + (day.month ?? 0) * 100 + (day.day ?? 0))
        return digits.utf8.reduce(0) { ($0 << 8) | Int($1) }
    }

    static func words(for theme: PuzzleTheme, on date: Date, timeZone: TimeZone = .current) -> [Word] {
        var generator = SeededRandomNumberGenerator(seed: seed(for: date, timeZone: timeZone))
        return WordList.dailyWords(for: theme, using: &generator)
    }

    /// The style a new Inkwell starts with. Seasonal styles go back to classic once their season is over.
    static func startingStyle(saved: String?, on date: Date) -> String {
        let saved = saved ?? PuzzleTheme.classic.id
        return PuzzleTheme.theme(for: saved).isInSeason(on: date) ? saved : PuzzleTheme.classic.id
    }

    /// Where each word starts, as parts of the page's width and height: rows of 3 near the middle.
    static func startingPlaces(count: Int) -> [(x: Double, y: Double)] {
        let tilesPerRow = 3
        let rows = 5
        let spacing = 0.005
        let tileWidth = (0.5 - (Double(tilesPerRow + 1) * spacing)) / Double(tilesPerRow)
        let tileHeight = tileWidth / 2
        let clusterWidth = Double(tilesPerRow) * tileWidth + (Double(tilesPerRow - 1) * spacing)
        let clusterHeight = Double(rows) * tileHeight + (Double(rows - 1) * spacing)
        let centerX = 0.6
        let centerY = 0.38

        return (0..<count).map { index in
            let row = index / tilesPerRow
            let column = index % tilesPerRow
            return (x: centerX - (clusterWidth / 2) + (Double(column) * (tileWidth + spacing)),
                    y: centerY - (clusterHeight / 2) + (Double(row) * (tileHeight + spacing)))
        }
    }
}
