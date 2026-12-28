//
//  ReminderTime.swift
//  inkwellpoetry
//

import Foundation
import UserNotifications

enum ReminderTime {
    /// 12 AM is midnight (0) and 12 PM is noon (12).
    static func hour24(hour: Int, isAM: Bool) -> Int {
        hour % 12 + (isAM ? 0 : 12)
    }

    /// `day` counts from Sunday = 0, as the day buttons do. Apple counts from Sunday = 1.
    static func components(day: Int, hour: Int, minute: Int, isAM: Bool) -> DateComponents {
        DateComponents(hour: hour24(hour: hour, isAM: isAM), minute: minute, weekday: day + 1)
    }

    /// Versions up to 1.0.9 set 12 PM reminders for midnight. Gives the right time for one of those,
    /// or nil to leave it alone. 12 AM ones rang at noon and stay there: someone may have wanted noon,
    /// and an update shouldn't wake anybody at midnight.
    static func corrected(_ scheduled: DateComponents, id: String, noonIDs: Set<String>) -> DateComponents? {
        guard noonIDs.contains(id), scheduled.hour == 0 else { return nil }
        var fixed = scheduled
        fixed.hour = 12
        return fixed
    }

    /// `noonIDs` are the notifications of the saved reminders that say 12 PM. Saved reminders sync between
    /// devices and notifications don't, so each one is only moved by its own saved reminder.
    static func fixScheduledReminders(noonIDs: Set<String>) async {
        guard !noonIDs.isEmpty else { return }
        let center = UNUserNotificationCenter.current()
        for request in await center.pendingNotificationRequests() {
            guard let trigger = request.trigger as? UNCalendarNotificationTrigger,
                  let fixed = corrected(trigger.dateComponents, id: request.identifier, noonIDs: noonIDs) else { continue }
            let newTrigger = UNCalendarNotificationTrigger(dateMatching: fixed, repeats: trigger.repeats)
            // The same identifier replaces the old one
            try? await center.add(UNNotificationRequest(identifier: request.identifier, content: request.content, trigger: newTrigger))
        }
    }
}
