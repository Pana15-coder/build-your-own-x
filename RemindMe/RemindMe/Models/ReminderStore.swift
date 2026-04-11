//
//  ReminderStore.swift
//  RemindMe
//

import Foundation
import Combine

/// Persistent, observable storage for reminders.
/// Uses a JSON file in the app's Documents directory - simple, robust and
/// easy to reason about for this single-user app.
@MainActor
final class ReminderStore: ObservableObject {
    /// Shared instance so App Intents (which can't easily access SwiftUI's
    /// environment) and widgets can reach the same source of truth.
    static let shared = ReminderStore()

    @Published var reminders: [Reminder] = []

    private let filename = "reminders.json"
    private var fileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        return docs.appendingPathComponent(filename)
    }

    init() {
        load()
    }

    // MARK: - Derived views

    var today: [Reminder] {
        reminders
            .filter { !$0.isBrainDump && !$0.isDone && ($0.isToday || $0.isOverdue) }
            .sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var upcoming: [Reminder] {
        reminders
            .filter { !$0.isBrainDump && !$0.isDone && !$0.isToday && !$0.isOverdue && $0.dueDate != nil }
            .sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
    }

    var brainDump: [Reminder] {
        reminders
            .filter { $0.isBrainDump && !$0.isDone }
            .sorted { $0.createdAt > $1.createdAt }
    }

    var completed: [Reminder] {
        reminders
            .filter { $0.isDone }
            .sorted { ($0.completedAt ?? .distantPast) > ($1.completedAt ?? .distantPast) }
    }

    // MARK: - CRUD

    func add(_ reminder: Reminder) {
        reminders.append(reminder)
        save()
        NotificationManager.shared.schedule(reminder)
    }

    func update(_ reminder: Reminder) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[idx] = reminder
        save()
        NotificationManager.shared.cancel(reminder)
        if !reminder.isDone {
            NotificationManager.shared.schedule(reminder)
        }
    }

    func delete(_ reminder: Reminder) {
        reminders.removeAll { $0.id == reminder.id }
        NotificationManager.shared.cancel(reminder)
        save()
    }

    func toggleDone(_ reminder: Reminder) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }

        // Recurring reminders: completing advances the due date rather than
        // marking done, so the streak continues automatically.
        if !reminder.isDone,
           let rule = reminders[idx].recurrence,
           let current = reminders[idx].dueDate,
           let next = rule.nextOccurrence(after: current)
        {
            NotificationManager.shared.cancel(reminders[idx])
            reminders[idx].dueDate = next
            reminders[idx].completedAt = Date()  // tracked for stats
            save()
            NotificationManager.shared.schedule(reminders[idx])
            HapticManager.success()
            return
        }

        reminders[idx].isDone.toggle()
        reminders[idx].completedAt = reminders[idx].isDone ? Date() : nil
        save()
        if reminders[idx].isDone {
            NotificationManager.shared.cancel(reminders[idx])
            HapticManager.success()
        } else {
            NotificationManager.shared.schedule(reminders[idx])
        }
    }

    func toggleSubtask(reminderID: UUID, subtaskID: UUID) {
        guard let rIdx = reminders.firstIndex(where: { $0.id == reminderID }),
              let sIdx = reminders[rIdx].subtasks.firstIndex(where: { $0.id == subtaskID }) else { return }
        reminders[rIdx].subtasks[sIdx].isDone.toggle()
        // Auto-complete parent when every subtask is done.
        if reminders[rIdx].subtasks.allSatisfy(\.isDone) && !reminders[rIdx].subtasks.isEmpty {
            reminders[rIdx].isDone = true
            reminders[rIdx].completedAt = Date()
            NotificationManager.shared.cancel(reminders[rIdx])
            HapticManager.success()
        }
        save()
    }

    func snooze(_ reminder: Reminder, by interval: TimeInterval) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        let newDate = max(Date(), reminder.dueDate ?? Date()).addingTimeInterval(interval)
        reminders[idx].dueDate = newDate
        save()
        NotificationManager.shared.cancel(reminders[idx])
        NotificationManager.shared.schedule(reminders[idx])
        HapticManager.light()
    }

    /// Move a brain-dump item into the scheduled list.
    func promote(_ reminder: Reminder, to date: Date) {
        guard let idx = reminders.firstIndex(where: { $0.id == reminder.id }) else { return }
        reminders[idx].isBrainDump = false
        reminders[idx].dueDate = date
        save()
        NotificationManager.shared.schedule(reminders[idx])
    }

    func cleanupCompletedNudges() {
        // Cancel any still-pending nudge notifications for completed reminders.
        for reminder in reminders where reminder.isDone {
            NotificationManager.shared.cancel(reminder)
        }
    }

    // MARK: - Persistence

    func save() {
        do {
            let data = try JSONEncoder().encode(reminders)
            try data.write(to: fileURL, options: .atomic)
        } catch {
            print("Failed to save reminders: \(error)")
        }
    }

    private func load() {
        guard FileManager.default.fileExists(atPath: fileURL.path) else {
            reminders = Reminder.samples
            return
        }
        do {
            let data = try Data(contentsOf: fileURL)
            reminders = try JSONDecoder().decode([Reminder].self, from: data)
        } catch {
            print("Failed to load reminders: \(error)")
            reminders = []
        }
    }
}

extension Reminder {
    /// Friendly starter content so the app doesn't look empty on first launch.
    static var samples: [Reminder] {
        let cal = Calendar.current
        return [
            Reminder(
                title: "Drink a glass of water",
                notes: "Hydration first. You deserve it.",
                dueDate: cal.date(byAdding: .minute, value: 5, to: Date()),
                priority: .low,
                nudgeMode: .gentle
            ),
            Reminder(
                title: "Start the thing you've been avoiding",
                notes: "Just open the file. That's the whole task.",
                dueDate: cal.date(byAdding: .hour, value: 1, to: Date()),
                priority: .high,
                nudgeMode: .persistent,
                subtasks: [
                    Subtask(title: "Open the app"),
                    Subtask(title: "Stare at it for 2 minutes"),
                    Subtask(title: "Type one sentence")
                ]
            ),
            Reminder(
                title: "Call the dentist",
                priority: .urgent,
                isBrainDump: true
            )
        ]
    }
}
