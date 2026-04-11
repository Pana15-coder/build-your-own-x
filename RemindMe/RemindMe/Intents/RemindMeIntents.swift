//
//  RemindMeIntents.swift
//  RemindMe
//
//  App Intents expose core actions to Siri, Shortcuts, Spotlight, and
//  the iOS 17 Action Button / Control Center. These run in the main
//  app target on iOS 16+.
//

import AppIntents
import Foundation

/// "Add a reminder" — the most useful Siri action for an ADHD app.
struct AddReminderIntent: AppIntent {
    static var title: LocalizedStringResource = "Add Reminder"
    static var description = IntentDescription(
        "Quickly capture a reminder without opening the app.",
        categoryName: "Reminders"
    )

    @Parameter(title: "What should I remind you about?")
    var text: String

    @Parameter(title: "When?", default: nil)
    var when: Date?

    @Parameter(title: "Priority", default: .medium)
    var priority: PriorityIntent

    static var parameterSummary: some ParameterSummary {
        Summary("Remind me to \(\.$text) at \(\.$when) with priority \(\.$priority)")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let reminder = Reminder(
            title: text,
            dueDate: when,
            priority: priority.asPriority,
            nudgeMode: when == nil ? .single : .gentle,
            isBrainDump: when == nil
        )
        ReminderStore.shared.add(reminder)
        let line = when == nil
            ? "Got it. Dropped '\(text)' into your Brain Dump."
            : "Got it. I'll remind you about '\(text)'."
        return .result(dialog: IntentDialog(stringLiteral: line))
    }
}

/// "Open Brain Dump" — jumps straight to the inbox tab for voice capture.
struct OpenBrainDumpIntent: AppIntent {
    static var title: LocalizedStringResource = "Open Brain Dump"
    static var description = IntentDescription(
        "Jump into the Brain Dump inbox to capture a thought."
    )
    static var openAppWhenRun: Bool = true

    @MainActor
    func perform() async throws -> some IntentResult {
        return .result()
    }
}

/// Shortcut-compatible mirror of `Priority`.
enum PriorityIntent: String, AppEnum {
    case low, medium, high, urgent

    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Priority"
    static var caseDisplayRepresentations: [PriorityIntent: DisplayRepresentation] = [
        .low: "Chill",
        .medium: "Normal",
        .high: "Important",
        .urgent: "Urgent"
    ]

    var asPriority: Priority {
        switch self {
        case .low: return .low
        case .medium: return .medium
        case .high: return .high
        case .urgent: return .urgent
        }
    }
}

/// Registers app shortcuts shown in the Shortcuts app and Spotlight.
struct RemindMeShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: AddReminderIntent(),
            phrases: [
                "Add a reminder in \(.applicationName)",
                "Remind me with \(.applicationName)"
            ],
            shortTitle: "Add Reminder",
            systemImageName: "bell.badge.fill"
        )
        AppShortcut(
            intent: OpenBrainDumpIntent(),
            phrases: [
                "Open Brain Dump in \(.applicationName)",
                "Brain dump in \(.applicationName)"
            ],
            shortTitle: "Brain Dump",
            systemImageName: "brain.head.profile"
        )
    }
}
