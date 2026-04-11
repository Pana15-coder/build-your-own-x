//
//  FocusTimerView.swift
//  RemindMe
//

import SwiftUI
import Combine

/// A pomodoro-style focus timer for "body doubling" or just
/// externalising the urgency of a task. Big dial, no settings wall.
struct FocusTimerView: View {
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var duration: TimeInterval = 25 * 60
    @State private var remaining: TimeInterval = 25 * 60
    @State private var isRunning: Bool = false
    @State private var selectedPreset: Int = 25
    @State private var currentTask: Reminder?
    @State private var showTaskPicker = false

    let presets = [5, 15, 25, 45]
    private let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                VStack(spacing: 28) {
                    header

                    dial

                    presetPicker

                    taskLink

                    controls

                    Spacer()
                }
                .padding(.horizontal, 20)
                .padding(.top, 12)
            }
            .navigationBarTitleDisplayMode(.inline)
            .onReceive(timer) { _ in tick() }
            .sheet(isPresented: $showTaskPicker) {
                TaskPickerSheet(selected: $currentTask)
                    .presentationDetents([.medium, .large])
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Focus")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.subtleText)
                .textCase(.uppercase)
            Text("One thing, one timer")
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.text)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var dial: some View {
        ZStack {
            Circle()
                .stroke(Theme.card, lineWidth: 18)

            Circle()
                .trim(from: 0, to: CGFloat(progress))
                .stroke(
                    AngularGradient(
                        colors: [Theme.accent, Theme.accent.opacity(0.4), Theme.accent],
                        center: .center
                    ),
                    style: StrokeStyle(lineWidth: 18, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(reduceMotion ? nil : .linear(duration: 0.3), value: progress)

            VStack(spacing: 6) {
                Text(timeString)
                    .font(.system(size: 64, weight: .bold, design: .rounded))
                    .foregroundStyle(Theme.text)
                    .monospacedDigit()
                Text(isRunning ? "Locked in" : "Tap start")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(Theme.subtleText)
            }
        }
        .frame(height: 280)
        .padding(.vertical, 10)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Focus timer")
        .accessibilityValue("\(Int(remaining / 60)) minutes \(Int(remaining) % 60) seconds remaining")
    }

    private var presetPicker: some View {
        HStack(spacing: 10) {
            ForEach(presets, id: \.self) { mins in
                Button {
                    selectedPreset = mins
                    duration = TimeInterval(mins * 60)
                    if !isRunning { remaining = duration }
                    HapticManager.selection()
                } label: {
                    Text("\(mins)m")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(selectedPreset == mins ? .white : Theme.subtleText)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(selectedPreset == mins ? Theme.accent : Theme.card)
                        )
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var taskLink: some View {
        Button {
            showTaskPicker = true
        } label: {
            HStack {
                Image(systemName: "target")
                    .foregroundStyle(Theme.accent)
                Text(currentTask?.title ?? "Pick a task to focus on (optional)")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundStyle(currentTask == nil ? Theme.subtleText : Theme.text)
                    .lineLimit(1)
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.subtleText)
            }
            .padding(14)
            .background(RoundedRectangle(cornerRadius: 14).fill(Theme.card))
        }
        .buttonStyle(.plain)
    }

    private var controls: some View {
        HStack(spacing: 16) {
            Button {
                remaining = duration
                isRunning = false
                HapticManager.light()
            } label: {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(Theme.text)
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(Theme.card))
            }

            Button {
                isRunning.toggle()
                HapticManager.medium()
                if #available(iOS 16.1, *) {
                    if isRunning {
                        LiveActivityManager.start(duration: remaining, taskTitle: currentTask?.title)
                    } else {
                        LiveActivityManager.end()
                    }
                }
            } label: {
                Image(systemName: isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 84, height: 84)
                    .background(
                        Circle().fill(
                            LinearGradient(
                                colors: [Theme.accent, Theme.accent.opacity(0.7)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    )
                    .shadow(color: Theme.accent.opacity(0.5), radius: 20)
            }

            Button {
                if let task = currentTask {
                    store.toggleDone(task)
                    currentTask = nil
                    HapticManager.success()
                }
            } label: {
                Image(systemName: "checkmark")
                    .font(.system(size: 22, weight: .bold))
                    .foregroundStyle(currentTask != nil ? Theme.text : Theme.subtleText)
                    .frame(width: 64, height: 64)
                    .background(Circle().fill(Theme.card))
            }
            .disabled(currentTask == nil)
        }
    }

    // MARK: - Timer logic

    private var progress: Double {
        guard duration > 0 else { return 0 }
        return 1 - (remaining / duration)
    }

    private var timeString: String {
        let m = Int(remaining) / 60
        let s = Int(remaining) % 60
        return String(format: "%02d:%02d", m, s)
    }

    private func tick() {
        guard isRunning else { return }
        if remaining > 0 {
            remaining -= 1
            if remaining == 0 {
                isRunning = false
                HapticManager.success()
                if #available(iOS 16.1, *) {
                    LiveActivityManager.end()
                }
            }
        }
    }
}

private struct TaskPickerSheet: View {
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss
    @Binding var selected: Reminder?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 10) {
                        ForEach(store.today + store.upcoming) { reminder in
                            Button {
                                selected = reminder
                                dismiss()
                            } label: {
                                HStack {
                                    Image(systemName: reminder.priority.systemImage)
                                        .foregroundStyle(reminder.priority.color)
                                    Text(reminder.title)
                                        .foregroundStyle(Theme.text)
                                    Spacer()
                                }
                                .cardStyle()
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
            .navigationTitle("Choose a task")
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
    FocusTimerView()
        .environmentObject(ReminderStore())
        .preferredColorScheme(.dark)
}
