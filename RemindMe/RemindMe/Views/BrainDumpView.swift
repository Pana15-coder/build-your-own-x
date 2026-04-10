//
//  BrainDumpView.swift
//  RemindMe
//

import SwiftUI

/// A friction-free inbox for capturing thoughts before they vanish.
/// Type, hit return, next thought. Organize later (or never).
struct BrainDumpView: View {
    @EnvironmentObject private var store: ReminderStore
    @State private var draft: String = ""
    @FocusState private var inputFocused: Bool

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(alignment: .leading, spacing: 16) {
                    header

                    inputBar

                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(store.brainDump) { reminder in
                                BrainDumpRow(reminder: reminder)
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 8)

                        if store.brainDump.isEmpty {
                            emptyState
                        }

                        Spacer(minLength: 160)
                    }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Inbox")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.subtleText)
                .textCase(.uppercase)
            Text("Brain Dump")
                .font(.system(size: 38, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.text)
            Text("Get it out of your head. Sort later.")
                .font(.system(size: 15))
                .foregroundStyle(Theme.subtleText)
        }
        .padding(.horizontal, 20)
        .padding(.top, 12)
    }

    private var inputBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "pencil.and.scribble")
                .foregroundStyle(Theme.accent)
            TextField("What's on your mind?", text: $draft)
                .focused($inputFocused)
                .submitLabel(.done)
                .foregroundStyle(Theme.text)
                .onSubmit(commit)
            if !draft.isEmpty {
                Button(action: commit) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(Theme.accent)
                }
            }
        }
        .padding(14)
        .background(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .fill(Theme.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: Theme.cornerRadius)
                .stroke(inputFocused ? Theme.accent : Theme.divider, lineWidth: 1.5)
        )
        .padding(.horizontal, 20)
        .animation(.easeInOut(duration: 0.2), value: inputFocused)
    }

    private func commit() {
        let trimmed = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        store.add(Reminder(title: trimmed, isBrainDump: true))
        draft = ""
        HapticManager.light()
    }

    private var emptyState: some View {
        VStack(spacing: 10) {
            Image(systemName: "brain.head.profile")
                .font(.system(size: 40))
                .foregroundStyle(Theme.accent)
            Text("Clear head, clear list")
                .font(.headline)
                .foregroundStyle(Theme.text)
            Text("Quick thoughts land here without dates or decisions.")
                .font(.subheadline)
                .foregroundStyle(Theme.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 40)
    }
}

/// A lightweight row for the brain dump - swipe to promote or delete.
private struct BrainDumpRow: View {
    let reminder: Reminder
    @EnvironmentObject private var store: ReminderStore
    @State private var showSchedule = false

    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(reminder.priority.color)
                .frame(width: 10, height: 10)

            Text(reminder.title)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Theme.text)
                .lineLimit(2)

            Spacer()

            Button {
                showSchedule = true
            } label: {
                Image(systemName: "calendar.badge.plus")
                    .foregroundStyle(Theme.accent)
            }
            .buttonStyle(.plain)

            Button {
                store.delete(reminder)
                HapticManager.light()
            } label: {
                Image(systemName: "trash")
                    .foregroundStyle(Theme.subtleText)
            }
            .buttonStyle(.plain)
        }
        .cardStyle()
        .sheet(isPresented: $showSchedule) {
            SchedulePromotionSheet(reminder: reminder)
                .presentationDetents([.medium])
        }
    }
}

/// Sheet for turning a brain-dump item into a scheduled reminder.
private struct SchedulePromotionSheet: View {
    let reminder: Reminder
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss
    @State private var date: Date = Date().addingTimeInterval(3600)

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    Text(reminder.title)
                        .font(.title3.bold())
                        .foregroundStyle(Theme.text)

                    DatePicker(
                        "When?",
                        selection: $date,
                        in: Date()...,
                        displayedComponents: [.date, .hourAndMinute]
                    )
                    .datePickerStyle(.graphical)
                    .tint(Theme.accent)

                    Button("Schedule it") {
                        store.promote(reminder, to: date)
                        HapticManager.success()
                        dismiss()
                    }
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(RoundedRectangle(cornerRadius: 16).fill(Theme.accent))

                    Spacer()
                }
                .padding()
            }
            .navigationTitle("Schedule")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    BrainDumpView()
        .environmentObject(ReminderStore())
        .preferredColorScheme(.dark)
}
