//
//  LiveActivityManager.swift
//  RemindMe
//
//  Thin wrapper around ActivityKit for the focus timer. Requires the
//  shared `FocusActivityAttributes.swift` to be added to both the app
//  target and the widget extension target.
//

import Foundation
#if canImport(ActivityKit)
import ActivityKit

@available(iOS 16.1, *)
enum LiveActivityManager {
    private static var current: Activity<FocusActivityAttributes>?

    static func start(duration: TimeInterval, taskTitle: String?) {
        guard ActivityAuthorizationInfo().areActivitiesEnabled else { return }
        let attributes = FocusActivityAttributes(sessionName: "Focus")
        let state = FocusActivityAttributes.ContentState(
            endDate: Date().addingTimeInterval(duration),
            taskTitle: taskTitle,
            isPaused: false
        )
        do {
            if #available(iOS 16.2, *) {
                current = try Activity.request(
                    attributes: attributes,
                    content: .init(state: state, staleDate: nil)
                )
            } else {
                current = try Activity.request(
                    attributes: attributes,
                    contentState: state
                )
            }
        } catch {
            print("Failed to start live activity: \(error)")
        }
    }

    static func end() {
        guard let activity = current else { return }
        Task {
            if #available(iOS 16.2, *) {
                await activity.end(nil, dismissalPolicy: .immediate)
            } else {
                await activity.end(dismissalPolicy: .immediate)
            }
        }
        current = nil
    }
}
#else
@available(iOS 16.1, *)
enum LiveActivityManager {
    static func start(duration: TimeInterval, taskTitle: String?) {}
    static func end() {}
}
#endif
