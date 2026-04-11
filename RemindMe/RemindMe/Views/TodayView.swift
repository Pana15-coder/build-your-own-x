//
//  TodayView.swift
//  RemindMe
//

import SwiftUI

/// Shows only what matters right now. Everything else is intentionally hidden
/// because too many items on screen = freeze.
struct TodayView: View {
    @EnvironmentObject private var store: ReminderStore
    @State private var showCompletedToast = false

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        header

                        StatsCard(snapshot: StatsManager.snapshot(from: store.reminders))

                        if store.today.isEmpty {
                            emptyState
                        } else {
                            VStack(spacing: 12) {
                                ForEach(store.today) { reminder in
                                    NavigationLink(value: reminder) {
                                        ReminderRow(reminder: reminder)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        if !store.upcoming.isEmpty {
                            sectionHeader("Later this week")
                            VStack(spacing: 12) {
                                ForEach(store.upcoming.prefix(5)) { reminder in
                                    NavigationLink(value: reminder) {
                                        ReminderRow(reminder: reminder, compact: true)
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                        }

                        Spacer(minLength: 160)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                }
            }
            .navigationDestination(for: Reminder.self) { reminder in
                ReminderDetailView(reminder: reminder)
            }
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(greeting)
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Theme.subtleText)
                .textCase(.uppercase)
            Text("Today")
                .font(.system(size: 42, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.text)
            Text(statusLine)
                .font(.system(size: 16, weight: .medium))
                .foregroundStyle(Theme.subtleText)
        }
        .padding(.top, 12)
    }

    private var greeting: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<22: return "Good evening"
        default: return "Late night"
        }
    }

    private var statusLine: String {
        let count = store.today.count
        switch count {
        case 0: return "You're clear for today. Breathe."
        case 1: return "One thing. You can do one thing."
        case 2...3: return "\(count) things today. Totally doable."
        default: return "\(count) things today. Pick one to start."
        }
    }

    private var emptyState: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.system(size: 44))
                .foregroundStyle(Theme.accent)
            Text("Nothing on the list")
                .font(.title2.bold())
                .foregroundStyle(Theme.text)
            Text("Enjoy the space, or tap + to capture a thought.")
                .font(.subheadline)
                .foregroundStyle(Theme.subtleText)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .cardStyle()
    }

    private func sectionHeader(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 15, weight: .bold))
            .foregroundStyle(Theme.subtleText)
            .textCase(.uppercase)
            .padding(.top, 12)
    }
}

#Preview {
    TodayView()
        .environmentObject(ReminderStore())
        .preferredColorScheme(.dark)
}
