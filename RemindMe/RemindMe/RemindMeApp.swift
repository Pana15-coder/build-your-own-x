//
//  RemindMeApp.swift
//  RemindMe
//
//  An ADHD-friendly reminder app.
//

import SwiftUI
import UserNotifications

@main
struct RemindMeApp: App {
    @StateObject private var store = ReminderStore.shared
    @Environment(\.scenePhase) private var scenePhase
    @AppStorage("remindme.onboarded") private var onboarded: Bool = false
    @State private var showOnboarding: Bool = false

    init() {
        NotificationManager.shared.registerCategories()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(store)
                .tint(Theme.accent)
                .preferredColorScheme(.dark)
                .onAppear {
                    NotificationManager.shared.store = store
                    if !onboarded { showOnboarding = true }
                }
                .fullScreenCover(isPresented: $showOnboarding) {
                    OnboardingView(isPresented: $showOnboarding)
                }
        }
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                store.save()
            } else if newPhase == .active {
                store.cleanupCompletedNudges()
            }
        }
    }
}
