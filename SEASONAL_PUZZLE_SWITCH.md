# Seasonal Puzzle Guide

Since 1.0.9, seasonal Inkwell styles switch on their own by date. No code edits or seasonal releases needed.

## Where it lives

`inkwellpoetry/DataModels/WordList.swift`, at the bottom:

- `PuzzleTheme`: one entry per style (id, button title, word lists, season dates)
- `PuzzleTheme.all`: every style, in button order
- `WordList.dailyWords(for:using:)`: builds the day's 19 tiles for any style

## Calendar

| Style | Dates |
|---|---|
| Classic 🎲 | all year |
| Winter ❄️ | Jan 1 – Feb 7 |
| Love 💌 | Feb 8 – Feb 29 |
| Nature 🌳 | Mar 1 – May 31 |
| Summer ☀️ | Jun 1 – Aug 31 |
| Autumn 🍂 | Sep 1 – Sep 30 |
| Spooky 👻 | Oct 1 – Oct 31 |
| Grateful 🥧 | Nov 1 – Nov 30 |
| Merry ☃️ | Dec 1 – Dec 31 |
| Swifty 😻 | all year |

Seasons must not overlap. A season can wrap past New Year (e.g. Dec 15 – Jan 6).

## How it behaves

- The style box shows 3 buttons: Classic, the current seasonal style, Swifty.
- If the Inkwell being viewed has an out-of-season style (e.g. an old October entry), that style takes the seasonal slot, so the box never needs a 4th button.
- A new day's Inkwell uses the player's saved style if it's in season; otherwise it goes back to Classic.

## Changing dates

Edit the `SeasonDates(...)` of that style in `PuzzleTheme`.

## Adding a style

1. Add its 4 word lists to `WordList` (nouns, verbs, adjectives, adverbs). Keep every word kid-friendly.
2. Add a `static let` theme in `PuzzleTheme` with an id like `"name 🙂"` (lowercase name, a space, one emoji). Never change an existing id: saved Inkwells use it.
3. Add it to `PuzzleTheme.all`.
4. Update the "different Inkwell styles" answer in `SettingsMenu.swift`.

## Testing a season

Change the device date (Settings > General > Date & Time, turn off Set Automatically), then open the app. This saves an Inkwell for that date (and syncs it to iCloud), so use a test device or delete it afterwards.
