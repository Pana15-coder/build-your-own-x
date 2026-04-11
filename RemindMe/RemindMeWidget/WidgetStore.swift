//
//  WidgetStore.swift
//  RemindMeWidget
//
//  Read-only helper the widget extension uses to load reminders from
//  disk. The main app writes to the same file in its Documents dir;
//  if you want lock-screen + cross-process access, wire up an App
//  Group and use the shared container URL instead.
//

import Foundation

enum WidgetStore {
    static func loadReminders() -> [Reminder] {
        guard let url = FileManager.default
            .urls(for: .documentDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("reminders.json"),
              let data = try? Data(contentsOf: url),
              let list = try? JSONDecoder().decode([Reminder].self, from: data)
        else { return [] }
        return list
    }
}
