import Foundation
import SwiftData

@Model
final class MoodEntry {
    var date: Date
    var mood: String
    var sessionDuration: Int

    init(date: Date, mood: String, sessionDuration: Int) {
        self.date = date
        self.mood = mood
        self.sessionDuration = sessionDuration
    }
}
