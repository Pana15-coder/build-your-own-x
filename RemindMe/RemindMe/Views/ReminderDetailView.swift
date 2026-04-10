//
//  ReminderDetailView.swift
//  RemindMe
//

import SwiftUI

struct ReminderDetailView: View {
    let reminder: Reminder
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss
    @State private var newSubtask: String = ""

    private var current: Reminder {
        store.reminders.first(where: { $0.id == reminder.id }) ?? reminder
    }

    var body: some View {
        ZStack {
            Theme.background.ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    header

                    if !current.notes.isEmpty {
                        Text(current.notes)
                            .font(.body)
                            .foregroundStyle(Theme.text.opacity(0.85))
                            .cardStyle()
                    }

                    metaCard

                    subtasksCard

                    snoozeCard

                    completeButton

                    deleteButton

                    Spacer(minLength: 40)
                }
                .padding(20)
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: current.priority.systemImage)
                    .foregroundStyle(current.priority.color)
                Text(current.priority.title.uppercased())
                    .font(.caption.bold())
                    .foregroundStyle(current.priority.color)
                Spacer()
                if current.isDone {
                    Label("Done", systemImage: "checkmark.seal.fill")
                        .font(.caption.bold())
                        .foregroundStyle(Theme.success)
                }
            }
            Text(current.title)
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.text)
        }
        .padding(.top, 8)
    }

    private var metaCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            if let due = current.dueDate {
                Label {
                    Text(due, format: .dateTime.weekday(.wide).month().day().hour().minute())
                        .foregroundStyle(Theme.text)
                } icon: {
                    Image(systemName: "clock.fill")
                        .foregroundStyle(current.isOverdue ? Theme.danger : Theme.accent)
                }
            }
            Label {
                Text(current.nudgeMode.title)
                    .foregroundStyle(Theme.text)
            } icon: {
                Image(systemName: current.nudgeMode.systemImage)
                    .foregroundStyle(Theme.accent)
            }
        }
        .cardStyle()
    }

    private var subtasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Label("Steps", systemImage: "list.bullet")
                    .foregroundStyle(Theme.text)
                Spacer()
                if !current.subtasks.isEmpty {
                    Text("\(Int(current.progress * 100))%")
                        .font(.caption.bold())
                        .foregroundStyle(Theme.accent)
                }
            }

            if current.subtasks.isEmpty {
                Text("No steps yet. Break it down below if it feels too big.")
                    .font(.caption)
                    .foregroundStyle(Theme.subtleText)
            } else {
                ForEach(current.subtasks) { sub in
                    Button {
                        store.toggleSubtask(reminderID: current.id, subtaskID: sub.id)
                        HapticManager.light()
                    } label: {
                        HStack {
                            Image(systemName: sub.isDone ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(sub.isDone ? Theme.success : Theme.subtleText)
                            Text(sub.title)
                                .foregroundStyle(sub.isDone ? Theme.subtleText : Theme.text)
                                .strikethrough(sub.isDone)
                            Spacer()
                        }
                        .padding(10)
                        .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardElevated))
                    }
                    .buttonStyle(.plain)
                }
            }

            HStack {
                Image(systemName: "plus.circle")
                    .foregroundStyle(Theme.accent)
                TextField("Add a tiny step", text: $newSubtask)
                    .foregroundStyle(Theme.text)
                    .onSubmit(addSubtask)
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardElevated))
        }
        .cardStyle()
    }

    private var snoozeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Snooze", systemImage: "zzz")
                .foregroundStyle(Theme.text)
            HStack(spacing: 8) {
                snoozeChip("5m", seconds: 5 * 60)
                snoozeChip("15m", seconds: 15 * 60)
                snoozeChip("1h", seconds: 60 * 60)
                snoozeChip("Tomorrow", seconds: 24 * 60 * 60)
            }
        }
        .cardStyle()
    }

    private func snoozeChip(_ label: String, seconds: TimeInterval) -> some View {
        Button {
            store.snooze(current, by: seconds)
        } label: {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(Theme.text)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardElevated))
        }
        .buttonStyle(.plain)
    }

    private var completeButton: some View {
        Button {
            store.toggleDone(current)
            if current.isDone { dismiss() }
        } label: {
            Label(
                current.isDone ? "Mark as not done" : "Mark as done",
                systemImage: current.isDone ? "arrow.uturn.backward" : "checkmark"
            )
            .font(.headline)
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(current.isDone ? Theme.subtleText : Theme.success)
            )
        }
        .buttonStyle(.plain)
    }

    private var deleteButton: some View {
        Button(role: .destructive) {
            store.delete(current)
            dismiss()
        } label: {
            Label("Delete", systemImage: "trash")
                .foregroundStyle(Theme.danger)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Theme.danger, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    private func addSubtask() {
        let trimmed = newSubtask.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        var updated = current
        updated.subtasks.append(Subtask(title: trimmed))
        store.update(updated)
        newSubtask = ""
        HapticManager.light()
    }
}

#Preview {
    NavigationStack {
        ReminderDetailView(reminder: Reminder.samples[1])
            .environmentObject(ReminderStore())
    }
    .preferredColorScheme(.dark)
}
