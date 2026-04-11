//
//  StatsManager.swift
//  RemindMe
//

import Foundation

/// Derives simple completion stats from the store. Kept as a pure computation
/// rather than a separate persistent store so we never fall out of sync.
enum StatsManager {
    struct Snapshot {
        var completedToday: Int
        var completedThisWeek: Int
        var streakDays: Int  // consecutive days with at least one completion, ending today (or yesterday if nothing today yet)
    }

    static func snapshot(from reminders: [Reminder], now: Date = Date()) -> Snapshot {
        let cal = Calendar.current
        let todayStart = cal.startOfDay(for: now)

        let doneWithDate = reminders.compactMap { r -> Date? in
            guard r.isDone, let d = r.completedAt else { return nil }
            return d
        }

        let completedToday = doneWithDate.filter { cal.isDateInToday($0) }.count

        let weekAgo = cal.date(byAdding: .day, value: -7, to: todayStart) ?? todayStart
        let completedThisWeek = doneWithDate.filter { $0 >= weekAgo }.count

        // Streak: walk backward from today; stop at the first empty day.
        // If today has no completions yet, allow starting from yesterday so the
        // user doesn't lose a streak at midnight.
        var streak = 0
        var cursor = todayStart
        let dayKeys = Set(doneWithDate.map { cal.startOfDay(for: $0) })
        if !dayKeys.contains(cursor) {
            // Allow grace if there's a streak ending yesterday.
            if let y = cal.date(byAdding: .day, value: -1, to: cursor), dayKeys.contains(y) {
                cursor = y
            } else {
                return Snapshot(completedToday: completedToday, completedThisWeek: completedThisWeek, streakDays: 0)
            }
        }
        while dayKeys.contains(cursor) {
            streak += 1
            cursor = cal.date(byAdding: .day, value: -1, to: cursor) ?? cursor
        }

        return Snapshot(
            completedToday: completedToday,
            completedThisWeek: completedThisWeek,
            streakDays: streak
        )
    }
}
