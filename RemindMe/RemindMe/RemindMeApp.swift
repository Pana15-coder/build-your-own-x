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
    @StateObject private var store = ReminderStore()
    @Environment(\.scenePhase) private var scenePhase

    init() {
        NotificationManager.shared.requestAuthorization()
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
