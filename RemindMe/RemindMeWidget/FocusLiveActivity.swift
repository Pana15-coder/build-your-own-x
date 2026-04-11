//
//  FocusLiveActivity.swift
//  RemindMeWidget
//
//  Live Activity that shows the focus timer countdown on the lock screen
//  and in the Dynamic Island. Requires iOS 16.1+.
//

import ActivityKit
import WidgetKit
import SwiftUI

@available(iOS 16.1, *)
struct FocusLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: FocusActivityAttributes.self) { context in
            // Lock screen / banner UI
            LockScreenView(context: context)
                .activityBackgroundTint(Color(red: 0.07, green: 0.08, blue: 0.12))
                .activitySystemActionForegroundColor(.white)

        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    Label("Focus", systemImage: "timer")
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                        .monospacedDigit()
                        .foregroundStyle(.white)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    if let title = context.state.taskTitle {
                        Text(title)
                            .font(.headline)
                            .foregroundStyle(.white)
                            .lineLimit(1)
                    }
                }
            } compactLeading: {
                Image(systemName: "timer")
                    .foregroundStyle(Color(red: 0.56, green: 0.44, blue: 0.95))
            } compactTrailing: {
                Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                    .monospacedDigit()
                    .frame(maxWidth: 48)
            } minimal: {
                Image(systemName: "timer")
                    .foregroundStyle(Color(red: 0.56, green: 0.44, blue: 0.95))
            }
        }
    }
}

@available(iOS 16.1, *)
private struct LockScreenView: View {
    let context: ActivityViewContext<FocusActivityAttributes>
    var body: some View {
        HStack(alignment: .center, spacing: 16) {
            Image(systemName: "timer")
                .font(.system(size: 32))
                .foregroundStyle(Color(red: 0.56, green: 0.44, blue: 0.95))
            VStack(alignment: .leading, spacing: 4) {
                Text(context.state.taskTitle ?? context.attributes.sessionName)
                    .font(.headline)
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text("Focus session")
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.6))
            }
            Spacer()
            Text(timerInterval: Date()...context.state.endDate, countsDown: true)
                .monospacedDigit()
                .font(.system(size: 32, weight: .bold, design: .rounded))
                .foregroundStyle(.white)
        }
        .padding()
    }
}
