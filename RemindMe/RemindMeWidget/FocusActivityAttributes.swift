//
//  FocusActivityAttributes.swift
//  RemindMe + RemindMeWidget (shared)
//
//  This file must belong to BOTH the app target and the widget target
//  (in File Inspector, tick both targets) so the two processes share
//  the same Activity definition.
//

import ActivityKit
import Foundation

public struct FocusActivityAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        public var endDate: Date
        public var taskTitle: String?
        public var isPaused: Bool

        public init(endDate: Date, taskTitle: String?, isPaused: Bool) {
            self.endDate = endDate
            self.taskTitle = taskTitle
            self.isPaused = isPaused
        }
    }

    public var sessionName: String

    public init(sessionName: String) {
        self.sessionName = sessionName
    }
}
