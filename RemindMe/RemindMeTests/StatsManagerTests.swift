//
//  StatsManagerTests.swift
//  RemindMeTests
//

import XCTest
@testable import RemindMe

final class StatsManagerTests: XCTestCase {
    func testEmptyReturnsZero() {
        let snapshot = StatsManager.snapshot(from: [], now: Date())
        XCTAssertEqual(snapshot.completedToday, 0)
        XCTAssertEqual(snapshot.completedThisWeek, 0)
        XCTAssertEqual(snapshot.streakDays, 0)
    }

    func testCountsCompletedToday() {
        let now = Date()
        let reminders = [
            done("a", at: now),
            done("b", at: now.addingTimeInterval(-60)),
            Reminder(title: "pending")
        ]
        let s = StatsManager.snapshot(from: reminders, now: now)
        XCTAssertEqual(s.completedToday, 2)
    }

    func testStreakOfThreeDaysEndingToday() {
        let cal = Calendar.current
        let now = cal.startOfDay(for: Date()).addingTimeInterval(12 * 3600)
        let reminders = [
            done("a", at: now),
            done("b", at: cal.date(byAdding: .day, value: -1, to: now)!),
            done("c", at: cal.date(byAdding: .day, value: -2, to: now)!),
            // gap
            done("d", at: cal.date(byAdding: .day, value: -4, to: now)!),
        ]
        let s = StatsManager.snapshot(from: reminders, now: now)
        XCTAssertEqual(s.streakDays, 3)
    }

    func testStreakAllowsGraceForUncompletedToday() {
        // If today has nothing yet, yesterday's streak should still count.
        let cal = Calendar.current
        let now = cal.startOfDay(for: Date()).addingTimeInterval(9 * 3600)
        let reminders = [
            done("a", at: cal.date(byAdding: .day, value: -1, to: now)!),
            done("b", at: cal.date(byAdding: .day, value: -2, to: now)!),
        ]
        let s = StatsManager.snapshot(from: reminders, now: now)
        XCTAssertEqual(s.streakDays, 2)
    }

    // MARK: - helpers
    private func done(_ title: String, at date: Date) -> Reminder {
        var r = Reminder(title: title)
        r.isDone = true
        r.completedAt = date
        return r
    }
}
