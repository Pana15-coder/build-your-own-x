//
//  Recurrence.swift
//  RemindMe
//

import Foundation

/// Simple recurrence rule. Intentionally smaller than RRULE - handles the
/// 95% of cases (daily, weekly on specific days, monthly, yearly) without
/// a library.
struct Recurrence: Codable, Hashable {
    enum Frequency: String, Codable, CaseIterable, Identifiable {
        case daily, weekly, monthly, yearly
        var id: String { rawValue }

        var title: String {
            switch self {
            case .daily: return "Daily"
            case .weekly: return "Weekly"
            case .monthly: return "Monthly"
            case .yearly: return "Yearly"
            }
        }
    }

    var frequency: Frequency
    var interval: Int = 1
    /// For weekly recurrences: weekday numbers (1 = Sunday ... 7 = Saturday).
    /// If empty, repeats on the reminder's weekday.
    var weekdays: Set<Int> = []
    /// Optional end date. `nil` means repeat forever.
    var endDate: Date?

    /// Returns the next occurrence strictly after `from`, or `nil` if the
    /// recurrence has ended.
    func nextOccurrence(after from: Date) -> Date? {
        if let end = endDate, from >= end { return nil }
        let cal = Calendar.current
        var candidate: Date?

        switch frequency {
        case .daily:
            candidate = cal.date(byAdding: .day, value: interval, to: from)
        case .weekly:
            if weekdays.isEmpty {
                candidate = cal.date(byAdding: .weekOfYear, value: interval, to: from)
            } else {
                // Look up to 14 days forward for the next matching weekday.
                for offset in 1...14 {
                    if let d = cal.date(byAdding: .day, value: offset, to: from),
                       weekdays.contains(cal.component(.weekday, from: d)) {
                        candidate = d
                        break
                    }
                }
            }
        case .monthly:
            candidate = cal.date(byAdding: .month, value: interval, to: from)
        case .yearly:
            candidate = cal.date(byAdding: .year, value: interval, to: from)
        }

        if let c = candidate, let end = endDate, c > end { return nil }
        return candidate
    }
}
