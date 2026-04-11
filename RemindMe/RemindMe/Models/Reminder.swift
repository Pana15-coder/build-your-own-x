//
//  Reminder.swift
//  RemindMe
//

import Foundation
import SwiftUI

/// Priority levels used to visually encode urgency at a glance.
/// ADHD brains respond well to bright, distinct colors.
enum Priority: String, Codable, CaseIterable, Identifiable {
    case low, medium, high, urgent

    var id: String { rawValue }

    var title: String {
        switch self {
        case .low: return "Chill"
        case .medium: return "Normal"
        case .high: return "Important"
        case .urgent: return "DO IT NOW"
        }
    }

    var color: Color {
        switch self {
        case .low: return Color(red: 0.40, green: 0.78, blue: 0.95)
        case .medium: return Color(red: 0.55, green: 0.85, blue: 0.55)
        case .high: return Color(red: 1.00, green: 0.72, blue: 0.30)
        case .urgent: return Color(red: 1.00, green: 0.36, blue: 0.44)
        }
    }

    var systemImage: String {
        switch self {
        case .low: return "leaf.fill"
        case .medium: return "circle.fill"
        case .high: return "exclamationmark.circle.fill"
        case .urgent: return "flame.fill"
        }
    }
}

/// How aggressively the reminder should nudge the user.
/// "Nudge" mode repeats the notification until the user marks it done -
/// a lifeline for ADHD folks who dismiss notifications and immediately forget.
enum NudgeMode: String, Codable, CaseIterable, Identifiable {
    case single       // one notification, like normal
    case gentle       // repeats every 15 minutes, up to 3 times
    case persistent   // repeats every 5 minutes until acknowledged

    var id: String { rawValue }

    var title: String {
        switch self {
        case .single: return "Once"
        case .gentle: return "Gentle nudges"
        case .persistent: return "Don't let me forget"
        }
    }

    var systemImage: String {
        switch self {
        case .single: return "bell"
        case .gentle: return "bell.badge"
        case .persistent: return "bell.and.waves.left.and.right.fill"
        }
    }

    var repeatInterval: TimeInterval? {
        switch self {
        case .single: return nil
        case .gentle: return 15 * 60
        case .persistent: return 5 * 60
        }
    }

    var maxRepeats: Int {
        switch self {
        case .single: return 1
        case .gentle: return 3
        case .persistent: return 20
        }
    }
}

/// A small step that breaks an overwhelming task into bite-size chunks.
struct Subtask: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var isDone: Bool = false
}

/// The core reminder model.
struct Reminder: Identifiable, Codable, Hashable {
    var id: UUID = UUID()
    var title: String
    var notes: String = ""
    var dueDate: Date?
    var priority: Priority = .medium
    var nudgeMode: NudgeMode = .single
    var subtasks: [Subtask] = []
    var isDone: Bool = false
    var createdAt: Date = Date()
    var completedAt: Date?
    /// When true, this lives in the Brain Dump inbox and has no schedule yet.
    var isBrainDump: Bool = false
    /// Optional recurrence rule; when set, completing rolls the due date forward.
    var recurrence: Recurrence? = nil
    /// Optional geofence trigger.
    var location: LocationTrigger? = nil

    var progress: Double {
        guard !subtasks.isEmpty else { return isDone ? 1 : 0 }
        let done = subtasks.filter { $0.isDone }.count
        return Double(done) / Double(subtasks.count)
    }

    var isOverdue: Bool {
        guard let dueDate, !isDone else { return false }
        return dueDate < Date()
    }

    var isToday: Bool {
        guard let dueDate else { return false }
        return Calendar.current.isDateInToday(dueDate)
    }
}
