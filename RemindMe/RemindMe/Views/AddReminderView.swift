//
//  AddReminderView.swift
//  RemindMe
//

import SwiftUI

/// Quick-capture form. Large targets, forgiving defaults, minimum clicks.
struct AddReminderView: View {
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss

    @State private var title: String = ""
    @State private var notes: String = ""
    @State private var hasDueDate: Bool = true
    @State private var dueDate: Date = Date().addingTimeInterval(60 * 60)
    @State private var priority: Priority = .medium
    @State private var nudgeMode: NudgeMode = .single
    @State private var subtaskDrafts: [String] = [""]
    @FocusState private var titleFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 18) {
                        titleField

                        notesField

                        dueDateCard

                        priorityCard

                        nudgeCard

                        subtasksCard

                        saveButton

                        Spacer(minLength: 40)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("New Reminder")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
            .onAppear { titleFocused = true }
        }
    }

    private var titleField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("What do you need to remember?")
                .font(.subheadline.bold())
                .foregroundStyle(Theme.subtleText)
            TextField("e.g. Take meds", text: $title)
                .focused($titleFocused)
                .font(.system(size: 22, weight: .semibold))
                .foregroundStyle(Theme.text)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        }
    }

    private var notesField: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Notes (optional)")
                .font(.subheadline.bold())
                .foregroundStyle(Theme.subtleText)
            TextField("Anything that helps future you", text: $notes, axis: .vertical)
                .lineLimit(2...4)
                .foregroundStyle(Theme.text)
                .padding(14)
                .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        }
    }

    private var dueDateCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Toggle(isOn: $hasDueDate) {
                Label("Schedule a time", systemImage: "calendar")
                    .foregroundStyle(Theme.text)
            }
            .tint(Theme.accent)

            if hasDueDate {
                DatePicker(
                    "",
                    selection: $dueDate,
                    in: Date().addingTimeInterval(-60)...,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .labelsHidden()
                .datePickerStyle(.compact)
                .tint(Theme.accent)

                HStack(spacing: 8) {
                    quickDateChip("+15m", seconds: 15 * 60)
                    quickDateChip("+1h", seconds: 60 * 60)
                    quickDateChip("Tonight", at: 20)
                    quickDateChip("Tomorrow AM", tomorrowAt: 9)
                }
            }
        }
        .cardStyle()
    }

    private func quickDateChip(_ label: String, seconds: TimeInterval) -> some View {
        Button {
            dueDate = Date().addingTimeInterval(seconds)
            HapticManager.selection()
        } label: {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(Theme.cardElevated))
        }
        .buttonStyle(.plain)
    }

    private func quickDateChip(_ label: String, at hour: Int) -> some View {
        Button {
            var components = Calendar.current.dateComponents([.year, .month, .day], from: Date())
            components.hour = hour
            components.minute = 0
            dueDate = Calendar.current.date(from: components) ?? Date()
            HapticManager.selection()
        } label: {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(Theme.cardElevated))
        }
        .buttonStyle(.plain)
    }

    private func quickDateChip(_ label: String, tomorrowAt hour: Int) -> some View {
        Button {
            let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: Date()) ?? Date()
            var components = Calendar.current.dateComponents([.year, .month, .day], from: tomorrow)
            components.hour = hour
            components.minute = 0
            dueDate = Calendar.current.date(from: components) ?? tomorrow
            HapticManager.selection()
        } label: {
            Text(label)
                .font(.caption.bold())
                .foregroundStyle(Theme.text)
                .padding(.horizontal, 12).padding(.vertical, 8)
                .background(Capsule().fill(Theme.cardElevated))
        }
        .buttonStyle(.plain)
    }

    private var priorityCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Priority", systemImage: "flag.fill")
                .foregroundStyle(Theme.text)
            HStack(spacing: 8) {
                ForEach(Priority.allCases) { p in
                    Button {
                        priority = p
                        HapticManager.selection()
                    } label: {
                        VStack(spacing: 4) {
                            Image(systemName: p.systemImage)
                                .foregroundStyle(priority == p ? .white : p.color)
                            Text(p.title)
                                .font(.system(size: 11, weight: .bold))
                                .foregroundStyle(priority == p ? .white : Theme.subtleText)
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(priority == p ? p.color : Theme.cardElevated)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .cardStyle()
    }

    private var nudgeCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Nudge style", systemImage: "bell.fill")
                .foregroundStyle(Theme.text)
            VStack(spacing: 8) {
                ForEach(NudgeMode.allCases) { mode in
                    Button {
                        nudgeMode = mode
                        HapticManager.selection()
                    } label: {
                        HStack {
                            Image(systemName: mode.systemImage)
                                .foregroundStyle(nudgeMode == mode ? .white : Theme.accent)
                            Text(mode.title)
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundStyle(nudgeMode == mode ? .white : Theme.text)
                            Spacer()
                            if nudgeMode == mode {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.white)
                            }
                        }
                        .padding(12)
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(nudgeMode == mode ? Theme.accent : Theme.cardElevated)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
        }
        .cardStyle()
    }

    private var subtasksCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label("Break it down (optional)", systemImage: "list.bullet.indent")
                .foregroundStyle(Theme.text)
            Text("Tiny steps beat big blockers.")
                .font(.caption)
                .foregroundStyle(Theme.subtleText)

            ForEach(subtaskDrafts.indices, id: \.self) { i in
                HStack {
                    Image(systemName: "circle")
                        .foregroundStyle(Theme.subtleText)
                    TextField("Small step", text: $subtaskDrafts[i])
                        .foregroundStyle(Theme.text)
                        .onSubmit {
                            if i == subtaskDrafts.count - 1 && !subtaskDrafts[i].isEmpty {
                                subtaskDrafts.append("")
                            }
                        }
                    if subtaskDrafts.count > 1 {
                        Button {
                            subtaskDrafts.remove(at: i)
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(Theme.subtleText)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(10)
                .background(RoundedRectangle(cornerRadius: 10).fill(Theme.cardElevated))
            }

            Button {
                subtaskDrafts.append("")
            } label: {
                Label("Add step", systemImage: "plus.circle.fill")
                    .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)
        }
        .cardStyle()
    }

    private var saveButton: some View {
        Button(action: save) {
            Text("Save reminder")
                .font(.headline)
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(
                            LinearGradient(
                                colors: [Theme.accent, Theme.accent.opacity(0.75)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        }
        .buttonStyle(.plain)
        .disabled(title.trimmingCharacters(in: .whitespaces).isEmpty)
        .opacity(title.trimmingCharacters(in: .whitespaces).isEmpty ? 0.4 : 1)
    }

    private func save() {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        let subtasks = subtaskDrafts
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .map { Subtask(title: $0) }
        let reminder = Reminder(
            title: trimmed,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines),
            dueDate: hasDueDate ? dueDate : nil,
            priority: priority,
            nudgeMode: nudgeMode,
            subtasks: subtasks,
            isBrainDump: !hasDueDate
        )
        store.add(reminder)
        HapticManager.success()
        dismiss()
    }
}

#Preview {
    AddReminderView()
        .environmentObject(ReminderStore())
        .preferredColorScheme(.dark)
}
