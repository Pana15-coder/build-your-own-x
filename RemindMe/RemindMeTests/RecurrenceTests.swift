//
//  RecurrenceTests.swift
//  RemindMeTests
//

import XCTest
@testable import RemindMe

final class RecurrenceTests: XCTestCase {
    private let cal = Calendar(identifier: .gregorian)

    func testDailyAdvancesOneDay() {
        let base = makeDate(2024, 6, 10, 9, 0)
        let rule = Recurrence(frequency: .daily, interval: 1)
        let next = rule.nextOccurrence(after: base)
        XCTAssertEqual(next, makeDate(2024, 6, 11, 9, 0))
    }

    func testDailyIntervalOfThree() {
        let base = makeDate(2024, 6, 10, 9, 0)
        let rule = Recurrence(frequency: .daily, interval: 3)
        let next = rule.nextOccurrence(after: base)
        XCTAssertEqual(next, makeDate(2024, 6, 13, 9, 0))
    }

    func testWeeklyWithoutSpecificDaysAdvancesSevenDays() {
        let base = makeDate(2024, 6, 10, 9, 0)
        let rule = Recurrence(frequency: .weekly, interval: 1)
        let next = rule.nextOccurrence(after: base)
        XCTAssertEqual(next, makeDate(2024, 6, 17, 9, 0))
    }

    func testWeeklyWithWeekdayPicksNextMatchingDay() {
        // Monday 2024-06-10; pick Wednesday (weekday 4)
        let base = makeDate(2024, 6, 10, 9, 0)
        let rule = Recurrence(frequency: .weekly, interval: 1, weekdays: [4])
        let next = rule.nextOccurrence(after: base)
        XCTAssertEqual(next, makeDate(2024, 6, 12, 9, 0))
    }

    func testMonthlyAdvancesOneMonth() {
        let base = makeDate(2024, 6, 10, 9, 0)
        let rule = Recurrence(frequency: .monthly, interval: 1)
        let next = rule.nextOccurrence(after: base)
        XCTAssertEqual(next, makeDate(2024, 7, 10, 9, 0))
    }

    func testEndDateStopsRecurrence() {
        let base = makeDate(2024, 6, 10, 9, 0)
        let end = makeDate(2024, 6, 15, 9, 0)
        let rule = Recurrence(frequency: .daily, interval: 10, endDate: end)
        XCTAssertNil(rule.nextOccurrence(after: base))
    }

    private func makeDate(_ y: Int, _ m: Int, _ d: Int, _ h: Int, _ min: Int) -> Date {
        var comps = DateComponents()
        comps.year = y; comps.month = m; comps.day = d
        comps.hour = h; comps.minute = min
        comps.timeZone = TimeZone(identifier: "UTC")
        return cal.date(from: comps)!
    }
}
