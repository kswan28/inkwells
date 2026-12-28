import SwiftUI
import SwiftData
import TelemetryDeck

struct ContentView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.colorScheme) private var colorScheme
    @Query private var entries: [InkwellEntryModel]
    @Query private var customPuzzleSettings: [CustomPuzzleSettingsModel]
    @Query private var reminders: [Reminder]
    @State private var contentOpacity: CGFloat = 0.0
    @State private var today = Date()
    @State private var isShowingHome = false
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                ZStack {
                    Color.whiteBackground
                        .ignoresSafeArea()
                    
                    VStack {
                        HStack {
                            SettingsMenu()
                            Spacer()
                        }
                        .padding(.top)
                        .padding(.horizontal)
                        .padding(.bottom, 10)
                        
                        ScrollView(showsIndicators: false) {
                        
                                VStack {
                                    NavigationLink {
                                        if let todayEntry = getTodayEntry() {
                                            GameViewNoDrawing2(entry: todayEntry, isPuzzleCompleted: todayEntry.isCompleted)
                                        } else {
                                            let newEntry = getPuzzleOfTheDay()
                                            GameViewNoDrawing2(entry: newEntry, isPuzzleCompleted: false)
                                                .onAppear {
                                                    modelContext.insert(newEntry)
                                                    try? modelContext.save()
                                                }
                                        }
                                    } label: {
                                        TodayInkwellButton(geometry: geometry)
                                    }
                                    
                                    NavigationLink {
                                        ArchiveView()
                                    } label: {
                                        ArchivesButton(geometry: geometry, colorScheme: colorScheme)
                                    }
                                }
                                .opacity(contentOpacity)
                            
                        }
                    }
                }
                .onAppear {
                    isShowingHome = true
                    startNewDayIfNeeded()
                    withAnimation(.easeIn(duration: 0.75)) {
                                          contentOpacity = 1.0
                                      }
                }
                .onDisappear {
                    isShowingHome = false
                }
                .task {
                    let atNoon = reminders.filter { $0.hour == 12 && $0.isAM == false }
                    await ReminderTime.fixScheduledReminders(noonIDs: Set(atNoon.compactMap(\.notificationID)))
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
                    startNewDayIfNeeded()
                }
                .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in
                    startNewDayIfNeeded()
                }
            }
        }
    }
    
    /// The app can stay open overnight. A new day starts on this page only,
    /// so a poem doesn't change while someone is writing it.
    private func startNewDayIfNeeded() {
        if isShowingHome && !Calendar.current.isDateInToday(today) {
            today = Date()
        }
    }
    
    private func getTodayEntry() -> InkwellEntryModel? {
        return entries.first(where: { Calendar.current.isDate($0.date, inSameDayAs: today) })
    }
    
    private func getPuzzleOfTheDay() -> InkwellEntryModel {
        let puzzleType = DailyInkwell.startingStyle(saved: customPuzzleSettings.first?.selectedPuzzleSet, on: today)
        let wordList = DailyInkwell.words(for: PuzzleTheme.theme(for: puzzleType), on: today)
        let tileLocations = DailyInkwell.startingPlaces(count: wordList.count).map {
            TileLocation(id: UUID(), xPercentage: $0.x, yPercentage: $0.y)
        }
        
        let pathData: [PathData] = []
        return InkwellEntryModel(date: today, wordList: wordList, tileLocations: tileLocations, pathData: pathData, puzzleType: puzzleType)
    }
}

struct TodayInkwellButton: View {
    let geometry: GeometryProxy
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color.darkNavy, lineWidth: 2)
                .fill(Color.lavender)
            
            VStack {
                Spacer()
                HStack {
                    Spacer()
                    Image("inkwell-logo")
                        .resizable()
                        .scaledToFit()
                    Spacer()
                }
                Spacer()
                HStack {
                    VStack(alignment: .leading) {
                        Text("GAME")
                            .foregroundStyle(.darkNavy)
                            .font(.dateHeader)
                        
                        Text("Today's Inkwell")
                            .foregroundStyle(.darkNavy)
                            .font(.screenInstruct)
                    }
                    Spacer()
                }
                .padding()
            }
        }
        .frame(height: geometry.size.height * 0.75)
        .padding(.horizontal)
        .padding(.top, 12)
        .padding(.bottom, 2)
    }
}

struct ArchivesButton: View {
    let geometry: GeometryProxy
    let colorScheme: ColorScheme
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 15)
                .stroke(colorScheme == .dark ? Color.darkNavy : Color.lavender, lineWidth: 2)
                .fill(colorScheme == .dark ? Color.allwhite : Color.allwhite)
                
            
            VStack {
                Spacer()
                HStack {
                    VStack(alignment: .leading) {
                        Text("ARCHIVES")
                            .foregroundStyle(.darkNavy)
                            .font(.dateHeader)
                        
                        Text("Your Inkwells")
                            .foregroundStyle(.darkNavy)
                            .font(.screenInstruct)
                    }
                    Spacer()
                }
                .padding()
            }
        }
        .frame(height: geometry.size.height * 0.125)
        .padding()
    }
}

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64

    init(seed: Int) {
        self.state = UInt64(seed)
    }

    mutating func next() -> UInt64 {
        state = state &+ 0x9e3779b97f4a7c15
        var z = state
        z = (z ^ (z >> 30)) &* 0xbf58476d1ce4e5b9
        z = (z ^ (z >> 27)) &* 0x94d049bb133111eb
        return z ^ (z >> 31)
    }
}

#Preview {
    ContentView()
}
