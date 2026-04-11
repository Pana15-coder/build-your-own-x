//
//  NotificationManager.swift
//  RemindMe
//

import Foundation
import UserNotifications
import UIKit
import CoreLocation

/// Handles scheduling local notifications, including "nudge" style
/// repeated reminders that re-fire until the user marks the task done.
final class NotificationManager: NSObject {
    static let shared = NotificationManager()

    weak var store: ReminderStore?

    private let center = UNUserNotificationCenter.current()

    override init() {
        super.init()
        center.delegate = self
    }

    func requestAuthorization() {
        center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error {
                print("Notification auth error: \(error)")
            }
            print("Notifications granted: \(granted)")
        }
    }

    // MARK: - Categories & actions

    static let categoryID = "REMINDME_CATEGORY"
    static let doneAction = "REMINDME_DONE"
    static let snooze5 = "REMINDME_SNOOZE_5"
    static let snooze15 = "REMINDME_SNOOZE_15"

    func registerCategories() {
        let done = UNNotificationAction(
            identifier: Self.doneAction,
            title: "Done",
            options: [.foreground]
        )
        let s5 = UNNotificationAction(
            identifier: Self.snooze5,
            title: "Snooze 5m",
            options: []
        )
        let s15 = UNNotificationAction(
            identifier: Self.snooze15,
            title: "Snooze 15m",
            options: []
        )
        let category = UNNotificationCategory(
            identifier: Self.categoryID,
            actions: [done, s5, s15],
            intentIdentifiers: [],
            options: []
        )
        center.setNotificationCategories([category])
    }

    // MARK: - Scheduling

    func schedule(_ reminder: Reminder) {
        guard !reminder.isDone, !reminder.isBrainDump else { return }

        let content = UNMutableNotificationContent()
        content.title = reminder.title
        content.body = reminder.notes.isEmpty ? "Tap to take action" : reminder.notes
        content.sound = .default
        content.categoryIdentifier = Self.categoryID
        content.userInfo = ["reminderID": reminder.id.uuidString]
        content.interruptionLevel = reminder.priority == .urgent ? .timeSensitive : .active

        // Location-based triggers fire in addition to (or instead of) the due date.
        if let loc = reminder.location {
            scheduleLocation(id: "\(reminder.id.uuidString)-loc", content: content, trigger: loc)
        }

        guard let dueDate = reminder.dueDate else { return }

        // Primary notification at the due time.
        scheduleSingle(
            id: reminder.id.uuidString,
            content: content,
            fireDate: dueDate
        )

        // Follow-up nudges for ADHD-friendly "don't let me forget" mode.
        if let interval = reminder.nudgeMode.repeatInterval {
            for i in 1..<reminder.nudgeMode.maxRepeats {
                let nudgeID = "\(reminder.id.uuidString)-nudge-\(i)"
                let nudgeDate = dueDate.addingTimeInterval(interval * Double(i))
                let nudgeContent = content.mutableCopy() as! UNMutableNotificationContent
                nudgeContent.title = "Still need to: \(reminder.title)"
                nudgeContent.body = nudgeMessages.randomElement() ?? "Gentle reminder"
                scheduleSingle(id: nudgeID, content: nudgeContent, fireDate: nudgeDate)
            }
        }
    }

    private func scheduleLocation(id: String, content: UNNotificationContent, trigger loc: LocationTrigger) {
        let region = CLCircularRegion(
            center: loc.coordinate,
            radius: loc.radius,
            identifier: id
        )
        region.notifyOnEntry = (loc.direction == .onArrival)
        region.notifyOnExit = (loc.direction == .onDeparture)
        let trigger = UNLocationNotificationTrigger(region: region, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request) { error in
            if let error {
                print("Failed to schedule location notification: \(error)")
            }
        }
    }

    private func scheduleSingle(id: String, content: UNNotificationContent, fireDate: Date) {
        guard fireDate > Date() else { return }
        let components = Calendar.current.dateComponents(
            [.year, .month, .day, .hour, .minute, .second],
            from: fireDate
        )
        let trigger = UNCalendarNotificationTrigger(dateMatching: components, repeats: false)
        let request = UNNotificationRequest(identifier: id, content: content, trigger: trigger)
        center.add(request) { error in
            if let error {
                print("Failed to schedule notification: \(error)")
            }
        }
    }

    func cancel(_ reminder: Reminder) {
        var ids = [reminder.id.uuidString, "\(reminder.id.uuidString)-loc"]
        for i in 1..<NudgeMode.persistent.maxRepeats {
            ids.append("\(reminder.id.uuidString)-nudge-\(i)")
        }
        center.removePendingNotificationRequests(withIdentifiers: ids)
        center.removeDeliveredNotifications(withIdentifiers: ids)
    }

    /// A pool of varied, compassionate nudge messages so repeated
    /// alerts don't feel like the same robot yelling at you.
    private let nudgeMessages = [
        "Hey, still thinking about this one?",
        "No pressure, but this is still waiting.",
        "Tiny step counts. Want to try one?",
        "Future you says thanks in advance.",
        "Two-minute rule: just start.",
        "You've got this. One small move."
    ]
}

// MARK: - Foreground presentation & action handling

extension NotificationManager: UNUserNotificationCenterDelegate {
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        let info = response.notification.request.content.userInfo
        guard
            let idString = info["reminderID"] as? String,
            let uuid = UUID(uuidString: idString)
        else {
            completionHandler()
            return
        }

        Task { @MainActor in
            guard let store = self.store,
                  let reminder = store.reminders.first(where: { $0.id == uuid }) else {
                completionHandler()
                return
            }
            switch response.actionIdentifier {
            case Self.doneAction:
                store.toggleDone(reminder)
            case Self.snooze5:
                store.snooze(reminder, by: 5 * 60)
            case Self.snooze15:
                store.snooze(reminder, by: 15 * 60)
            default:
                break
            }
            completionHandler()
        }
    }
}
