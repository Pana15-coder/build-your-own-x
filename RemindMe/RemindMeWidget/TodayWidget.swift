//
//  TodayWidget.swift
//  RemindMeWidget
//
//  Home screen / lock screen widget showing the next reminder due today.
//  Reads from the shared `reminders.json` file in the app's documents
//  directory (widgets share the container via the app group).
//

import WidgetKit
import SwiftUI

struct TodayEntry: TimelineEntry {
    let date: Date
    let next: Reminder?
    let doneToday: Int
}

struct TodayProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodayEntry {
        TodayEntry(date: Date(), next: nil, doneToday: 0)
    }

    func getSnapshot(in context: Context, completion: @escaping (TodayEntry) -> Void) {
        completion(load(now: Date()))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodayEntry>) -> Void) {
        let entry = load(now: Date())
        // Refresh every 15 minutes, or at the next due date if sooner.
        let refresh = entry.next?.dueDate.map { min($0, Date().addingTimeInterval(15 * 60)) }
            ?? Date().addingTimeInterval(15 * 60)
        completion(Timeline(entries: [entry], policy: .after(refresh)))
    }

    private func load(now: Date) -> TodayEntry {
        let reminders = WidgetStore.loadReminders()
        let cal = Calendar.current
        let next = reminders
            .filter { !$0.isDone && !$0.isBrainDump && ($0.dueDate.map { $0 >= now } ?? false) }
            .sorted { ($0.dueDate ?? .distantFuture) < ($1.dueDate ?? .distantFuture) }
            .first
        let doneToday = reminders.filter { r in
            guard r.isDone, let c = r.completedAt else { return false }
            return cal.isDateInToday(c)
        }.count
        return TodayEntry(date: now, next: next, doneToday: doneToday)
    }
}

struct TodayWidget: Widget {
    let kind: String = "TodayWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodayProvider()) { entry in
            TodayWidgetView(entry: entry)
                .containerBackground(for: .widget) {
                    LinearGradient(
                        colors: [
                            Color(red: 0.17, green: 0.13, blue: 0.30),
                            Color(red: 0.07, green: 0.08, blue: 0.12)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                }
        }
        .configurationDisplayName("Next up")
        .description("Your next reminder at a glance.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}

struct TodayWidgetView: View {
    var entry: TodayEntry
    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryRectangular:
            lockScreenLayout
        default:
            homeScreenLayout
        }
    }

    private var homeScreenLayout: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "bell.fill")
                    .foregroundStyle(Color(red: 0.56, green: 0.44, blue: 0.95))
                Text("Next up")
                    .font(.caption.bold())
                    .foregroundStyle(.white.opacity(0.7))
                Spacer()
                Label("\(entry.doneToday)", systemImage: "checkmark.seal.fill")
                    .font(.caption2.bold())
                    .foregroundStyle(.white.opacity(0.85))
            }
            if let next = entry.next {
                Text(next.title)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(2)
                if let due = next.dueDate {
                    Text(due, style: .time)
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.75))
                }
            } else {
                Text("All clear")
                    .font(.headline)
                    .foregroundStyle(.white)
                Text("Nothing on the list")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
        }
    }

    private var lockScreenLayout: some View {
        VStack(alignment: .leading) {
            if let next = entry.next {
                Text(next.title)
                    .font(.headline)
                    .lineLimit(2)
                if let due = next.dueDate {
                    Text(due, style: .time)
                        .font(.caption)
                }
            } else {
                Text("No reminders")
                    .font(.headline)
            }
        }
    }
}
