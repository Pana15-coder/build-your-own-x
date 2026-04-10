//
//  ContentView.swift
//  RemindMe
//

import SwiftUI

/// Root tab view.
///
/// Four tabs, each with one clear job - intentionally sparse navigation
/// so you never have to "figure out where I am" mid-thought.
struct ContentView: View {
    @EnvironmentObject private var store: ReminderStore
    @State private var showingQuickCapture = false
    @State private var selectedTab: Tab = .today

    enum Tab {
        case today, all, brainDump, focus
    }

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            TabView(selection: $selectedTab) {
                TodayView()
                    .tabItem { Label("Today", systemImage: "sun.max.fill") }
                    .tag(Tab.today)

                AllRemindersView()
                    .tabItem { Label("All", systemImage: "list.bullet.rectangle.fill") }
                    .tag(Tab.all)

                BrainDumpView()
                    .tabItem { Label("Brain Dump", systemImage: "brain.head.profile") }
                    .tag(Tab.brainDump)

                FocusTimerView()
                    .tabItem { Label("Focus", systemImage: "timer") }
                    .tag(Tab.focus)
            }

            // Floating quick-capture button - always one tap away.
            Button {
                HapticManager.medium()
                showingQuickCapture = true
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 64, height: 64)
                    .background(
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [Theme.accent, Theme.accent.opacity(0.7)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                    )
                    .shadow(color: Theme.accent.opacity(0.5), radius: 16, x: 0, y: 8)
            }
            .padding(.trailing, 20)
            .padding(.bottom, 90)
            .accessibilityLabel("Add reminder")
        }
        .sheet(isPresented: $showingQuickCapture) {
            AddReminderView()
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(ReminderStore())
}
