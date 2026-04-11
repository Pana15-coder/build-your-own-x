//
//  RemindMeWidgetBundle.swift
//  RemindMeWidget
//
//  The Widget Extension's @main entry. Registers every widget and
//  live activity exposed by the bundle.
//

import WidgetKit
import SwiftUI

@main
struct RemindMeWidgetBundle: WidgetBundle {
    var body: some Widget {
        TodayWidget()
        if #available(iOS 16.1, *) {
            FocusLiveActivity()
        }
    }
}
