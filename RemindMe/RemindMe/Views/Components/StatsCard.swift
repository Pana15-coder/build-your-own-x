//
//  StatsCard.swift
//  RemindMe
//

import SwiftUI

/// Compact "done today / week / streak" card shown at the top of the Today view.
/// Pure dopamine - every completion nudges these numbers up.
struct StatsCard: View {
    let snapshot: StatsManager.Snapshot

    var body: some View {
        HStack(spacing: 0) {
            stat(value: "\(snapshot.completedToday)", label: "Today", icon: "checkmark.circle.fill", tint: Theme.success)
            divider
            stat(value: "\(snapshot.completedThisWeek)", label: "This week", icon: "calendar", tint: Theme.accent)
            divider
            stat(value: "\(snapshot.streakDays)", label: "Day streak", icon: "flame.fill", tint: Theme.warning)
        }
        .cardStyle()
        .accessibilityElement(children: .combine)
        .accessibilityLabel(
            "Stats. \(snapshot.completedToday) completed today. \(snapshot.completedThisWeek) completed this week. \(snapshot.streakDays) day streak."
        )
    }

    private func stat(value: String, label: String, icon: String, tint: Color) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(tint)
                Text(value)
                    .font(.system(size: 22, weight: .heavy, design: .rounded))
                    .foregroundStyle(Theme.text)
                    .contentTransition(.numericText())
            }
            Text(label)
                .font(.caption2)
                .foregroundStyle(Theme.subtleText)
        }
        .frame(maxWidth: .infinity)
    }

    private var divider: some View {
        Rectangle()
            .fill(Theme.divider)
            .frame(width: 1, height: 36)
    }
}

#Preview {
    StatsCard(snapshot: .init(completedToday: 2, completedThisWeek: 11, streakDays: 5))
        .padding()
        .background(Theme.background)
        .preferredColorScheme(.dark)
}
