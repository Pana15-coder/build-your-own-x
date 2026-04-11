//
//  ReminderRow.swift
//  RemindMe
//

import SwiftUI

/// Standardized row used across Today and All Reminders views.
struct ReminderRow: View {
    let reminder: Reminder
    var compact: Bool = false
    @EnvironmentObject private var store: ReminderStore

    var body: some View {
        HStack(spacing: 14) {
            // Tap target to complete - big, satisfying.
            Button {
                store.toggleDone(reminder)
            } label: {
                ZStack {
                    Circle()
                        .stroke(reminder.priority.color, lineWidth: 2.5)
                        .frame(width: 28, height: 28)
                    if reminder.isDone {
                        Circle()
                            .fill(reminder.priority.color)
                            .frame(width: 22, height: 22)
                        Image(systemName: "checkmark")
                            .font(.system(size: 12, weight: .black))
                            .foregroundStyle(.white)
                    }
                }
            }
            .buttonStyle(.plain)
            .accessibilityLabel(reminder.isDone ? "Mark not done" : "Mark done")
            .accessibilityHint(reminder.title)

            VStack(alignment: .leading, spacing: 4) {
                Text(reminder.title)
                    .font(.system(size: compact ? 15 : 17, weight: .semibold))
                    .foregroundStyle(Theme.text)
                    .strikethrough(reminder.isDone)
                    .lineLimit(2)

                HStack(spacing: 8) {
                    if let due = reminder.dueDate {
                        Label {
                            Text(dueText(due))
                        } icon: {
                            Image(systemName: "clock")
                        }
                        .font(.caption)
                        .foregroundStyle(reminder.isOverdue ? Theme.danger : Theme.subtleText)
                    }

                    if reminder.nudgeMode != .single {
                        Image(systemName: reminder.nudgeMode.systemImage)
                            .font(.caption)
                            .foregroundStyle(Theme.accent)
                    }

                    if !reminder.subtasks.isEmpty {
                        Label {
                            Text("\(reminder.subtasks.filter(\.isDone).count)/\(reminder.subtasks.count)")
                        } icon: {
                            Image(systemName: "checklist")
                        }
                        .font(.caption)
                        .foregroundStyle(Theme.subtleText)
                    }
                }
            }

            Spacer()

            Image(systemName: reminder.priority.systemImage)
                .font(.system(size: 16))
                .foregroundStyle(reminder.priority.color)
        }
        .cardStyle()
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3)
                .fill(reminder.priority.color)
                .frame(width: 4)
                .padding(.vertical, 8)
                .padding(.leading, 0)
        }
    }

    private func dueText(_ date: Date) -> String {
        let formatter = DateFormatter()
        if Calendar.current.isDateInToday(date) {
            formatter.dateFormat = "h:mm a"
            return "Today \(formatter.string(from: date))"
        } else if Calendar.current.isDateInTomorrow(date) {
            formatter.dateFormat = "h:mm a"
            return "Tomorrow \(formatter.string(from: date))"
        } else {
            formatter.dateFormat = "MMM d, h:mm a"
            return formatter.string(from: date)
        }
    }
}

#Preview {
    VStack {
        ReminderRow(reminder: Reminder.samples[0])
        ReminderRow(reminder: Reminder.samples[1])
    }
    .padding()
    .background(Theme.background)
    .environmentObject(ReminderStore())
    .preferredColorScheme(.dark)
}
