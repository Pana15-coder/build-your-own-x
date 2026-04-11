# Remind Me

An iOS reminder app designed for ADHD brains. Built with SwiftUI for iOS 17+.

Remind Me exists because regular reminder apps assume you'll remember to look at
them. ADHD doesn't work that way. This app leans on bright colors, low friction
capture, persistent nudges, task chunking and a built-in focus timer.

## Feature map

- [Phase 1 — Core loop](#phase-1--core-loop)
- [Phase 2 — Polish](#phase-2--polish)
- [Phase 3 — System integration](#phase-3--system-integration)
- [Phase 4 — Reach & data](#phase-4--reach--data)
- [Phase 5 — Quality](#phase-5--quality)

## Phase 1 — Core loop

### 1. Today View
The home screen shows only what matters **now** - today's reminders and anything
overdue. Everything else is intentionally hidden to prevent overwhelm. A rotating
status line gives a friendly read on your load ("One thing. You can do one thing.").

### 2. Floating Quick-Capture button
A big, always-visible `+` button opens an add-reminder sheet from any tab.
Minimum-friction capture is the most important ADHD feature.

### 3. Brain Dump inbox
A dedicated tab where thoughts land with zero decisions. Type, hit return, next
thought. Later you can promote any item to a scheduled reminder via a small
`calendar.badge.plus` button - the sheet offers a date picker and that's it.

### 4. Nudge modes
Every reminder picks one of three notification styles:
- **Once** - one standard alert
- **Gentle nudges** - re-fires every 15 min, up to 3 times
- **Don't let me forget** - re-fires every 5 min, up to 20 times

Nudge messages are randomized from a compassionate pool ("No pressure, but
this is still waiting", "Tiny step counts. Want to try one?") so repeat
notifications don't feel like a robot scolding you.

Urgent-priority reminders use iOS `timeSensitive` interruption level so they
break through Focus modes.

### 5. Priority colors
Four distinct, high-contrast priority levels:
- `Chill` (blue leaf)
- `Normal` (green dot)
- `Important` (orange exclamation)
- `DO IT NOW` (red flame, time-sensitive)

The priority color appears as a left-edge stripe on each row so urgency reads
at a glance without needing to parse text.

### 6. Task chunking (subtasks)
Big tasks freeze ADHD brains. Every reminder can be broken into tiny subtasks
right in the add-form. The detail view lets you add more steps later, check
them off, and the parent auto-completes when every step is done.

The sample reminder "Start the thing you've been avoiding" ships with the
subtasks `Open the app` / `Stare at it for 2 minutes` / `Type one sentence`
as an example of the pattern.

### 7. Snooze + notification actions
Each notification includes inline actions: **Done**, **Snooze 5m**, **Snooze 15m**.
The detail view has larger snooze chips for 5m / 15m / 1h / tomorrow.
Snoozing reschedules the nudge chain automatically.

### 8. Focus timer (Pomodoro-style)
A dedicated tab with a 5/15/25/45-minute preset dial. You can optionally link
the timer to a reminder; a single checkmark button marks it done. The gradient
dial, haptics and big play button make it feel like a toy, not a chore.

### 9. Dark-first design + haptics
The UI ships dark by default because high-contrast dark themes are easier on
sensory-sensitive users. Every meaningful action triggers a small haptic so
progress feels physical - important for dopamine-seeking brains.

## Phase 2 — Polish

### 10. Onboarding
A 5-page walkthrough on first launch (`Views/OnboardingView.swift`). The final
page asks for notification permission *in context*, which yields a much higher
grant rate than a cold system prompt. Persisted via `@AppStorage("remindme.onboarded")`.

### 11. Stats + streak card
A compact "today / this week / streak" card sits at the top of the Today view
(`Views/Components/StatsCard.swift`). Computed purely from completion timestamps
by `Managers/StatsManager.swift` — no separate store, so it can never drift.
The streak counter has a grace period: if today has no completions yet but
yesterday did, yesterday's streak continues.

### 12. App icon
`Assets.xcassets/AppIcon.appiconset/Icon-1024.png` — a purple-to-dark gradient
with a white bell and a green completion badge, generated programmatically
so it's reproducible.

### 13. Accessibility
- VoiceOver labels on the reminder completion buttons
(`ReminderRow.swift`), stats card, focus dial and backup toolbar button.
- `@Environment(\.accessibilityReduceMotion)` honored in the focus timer
  dial animation.
- Dynamic Type respected via `.font(.system(size:))` ratios and `.headline`
  semantic fonts where appropriate.

## Phase 3 — System integration

### 14. Home & lock screen widgets
`RemindMeWidget/TodayWidget.swift` — small + medium home screen widget and
`accessoryRectangular` lock screen widget showing the next due reminder plus
a "done today" counter. Reads from the same `reminders.json` file the main
app writes (simple cross-process via the Documents directory; upgrade to an
App Group for multi-extension sharing).

### 15. Focus Live Activity
`RemindMeWidget/FocusLiveActivity.swift` + `FocusActivityAttributes.swift`
— Dynamic Island compact/expanded layouts and a lock-screen banner showing
the countdown in real time. The app-side `Managers/LiveActivityManager.swift`
wraps `ActivityKit` (with a fallback stub so it builds on older OSes) and is
invoked from `FocusTimerView` when play/pause is tapped. Requires
`NSSupportsLiveActivities = true` in the widget `Info.plist`.

### 16. App Intents (Siri + Shortcuts + Action Button)
`Intents/RemindMeIntents.swift` exposes two intents in the main app target
(iOS 16+):
- **`AddReminderIntent`** — `Remind me to <text> at <date> with priority <priority>`.
  Drops into the Brain Dump if no date is given, otherwise schedules with a
  Gentle nudge. Writes directly to `ReminderStore.shared`.
- **`OpenBrainDumpIntent`** — opens the app on the Brain Dump tab.

`RemindMeShortcuts: AppShortcutsProvider` registers both in the Shortcuts app
and Spotlight, so users can hit the Action Button on iPhone 15 Pro or bind to
Control Center without any extra config.

## Phase 4 — Reach & data

### 17. Recurring reminders
`Models/Recurrence.swift` defines a small `Recurrence` rule (daily / weekly /
monthly / yearly, with optional weekday filter and end date). The
`ReminderStore.toggleDone` shortcut rolls a recurring reminder forward to its
next occurrence instead of marking it done — the streak keeps accruing while
the item stays on the list. Covered by `RemindMeTests/RecurrenceTests.swift`.

### 18. Location-based triggers
`Models/LocationTrigger.swift` stores a geofence (lat/lon + radius + direction).
`NotificationManager.scheduleLocation(...)` wires it into a
`UNLocationNotificationTrigger`, so a reminder can fire "when I arrive at
home" or "when I leave the office". Info.plist carries the matching
`NSLocationWhenInUse` / `NSLocationAlwaysAndWhenInUse` usage strings.

### 19. Export / import backup
`Views/ImportExportView.swift` uses SwiftUI's `fileExporter` / `fileImporter`
with a `RemindersDocument: FileDocument` to write/read a pretty-printed JSON
blob. Imports merge by ID so you can't accidentally duplicate everything on
restore. Accessible via an `externaldrive.badge.icloud` button on the All
Reminders tab's toolbar.

## Phase 5 — Quality

### 20. Unit tests
- `RemindMeTests/RecurrenceTests.swift` — covers daily / weekly-with-weekday /
  monthly advancement, non-default intervals, and end-date termination.
- `RemindMeTests/StatsManagerTests.swift` — covers empty input, today counter,
  3-day streak ending today, and the "grace day" where yesterday's streak
  still counts before today's first completion.

### 21. Continuous integration
`.github/workflows/remindme-ios.yml` — runs on `macos-14` with Xcode 15.4,
builds the `RemindMe` scheme against the iPhone 15 / iOS 17.5 simulator and
runs the unit test bundle on every push / PR that touches `RemindMe/**`.

## Project layout

```
RemindMe/
|-- RemindMe.xcodeproj/           # Xcode project (main app target wired up)
|-- RemindMe/                     # Main app target
|   |-- RemindMeApp.swift         # @main entry + onboarding bootstrap
|   |-- ContentView.swift         # Root TabView + floating capture button
|   |-- Models/
|   |   |-- Reminder.swift        # Reminder, Priority, NudgeMode, Subtask
|   |   |-- ReminderStore.swift   # @MainActor ObservableObject + shared singleton
|   |   |-- Recurrence.swift      # Daily/weekly/monthly/yearly rules
|   |   |-- LocationTrigger.swift # Geofence model
|   |-- Managers/
|   |   |-- NotificationManager.swift   # Nudge chains + location triggers
|   |   |-- HapticManager.swift         # UIFeedbackGenerator wrapper
|   |   |-- StatsManager.swift          # Pure-function stats snapshot
|   |   |-- LiveActivityManager.swift   # ActivityKit wrapper for focus sessions
|   |-- Intents/
|   |   |-- RemindMeIntents.swift  # AddReminderIntent, OpenBrainDumpIntent, AppShortcutsProvider
|   |-- Theme/
|   |   |-- Theme.swift           # Color palette + CardBackground modifier
|   |-- Views/
|   |   |-- TodayView.swift
|   |   |-- AllRemindersView.swift
|   |   |-- BrainDumpView.swift
|   |   |-- FocusTimerView.swift
|   |   |-- AddReminderView.swift
|   |   |-- ReminderDetailView.swift
|   |   |-- OnboardingView.swift
|   |   |-- ImportExportView.swift
|   |   |-- Components/
|   |       |-- ReminderRow.swift
|   |       |-- StatsCard.swift
|   |-- Assets.xcassets/          # App icon + accent color
|   |-- Info.plist
|   |-- Preview Content/
|-- RemindMeWidget/               # Widget extension (manual target setup, see below)
|   |-- RemindMeWidgetBundle.swift
|   |-- TodayWidget.swift
|   |-- WidgetStore.swift
|   |-- FocusActivityAttributes.swift   # SHARED with main app target
|   |-- FocusLiveActivity.swift
|   |-- Info.plist
|-- RemindMeTests/                # Unit tests (manual target setup, see below)
|   |-- RecurrenceTests.swift
|   |-- StatsManagerTests.swift
```

### Wiring up the widget extension target

The widget extension's source is checked in but the Xcode target is not yet
scripted into the `.pbxproj` because widget extensions require a distinct
product type. To enable it:

1. In Xcode: **File → New → Target… → Widget Extension**. Name it
   `RemindMeWidget`. Uncheck "Include Configuration Intent" and "Include
   Live Activity" (we provide our own).
2. Delete the template files Xcode creates and drag in the files under
   `RemindMeWidget/`.
3. In **File Inspector** for `FocusActivityAttributes.swift`, tick *both*
   the `RemindMe` and `RemindMeWidget` target memberships so both processes
   share the same `ActivityAttributes` definition.
4. Set `NSSupportsLiveActivities = YES` in the widget's `Info.plist`
   (already the case in the shipped file).

### Wiring up the test target

1. In Xcode: **File → New → Target… → Unit Testing Bundle**. Name it
   `RemindMeTests`.
2. Drag the files from `RemindMeTests/` into the new target group.
3. In each test file, make sure `@testable import RemindMe` is present (it
   already is in the shipped tests).

Both targets are skipped from the programmatic `.pbxproj` update in this
branch specifically because they use different Xcode product types — trying
to synthesize a widget extension target by hand is a reliable way to get an
unparseable project file. A one-time manual setup is a much smaller cost
than a broken `.pbxproj`.

## Running it

1. Open `RemindMe.xcodeproj` in Xcode 15 or newer.
2. Select an iOS 17+ simulator or device.
3. Press Run.

On first launch the app asks for notification permission (needed for nudges)
and seeds the list with three sample reminders. Data persists to
`Documents/reminders.json`.

## Architecture notes

- **Single source of truth** - `ReminderStore` is an `@MainActor
  ObservableObject` held in `@StateObject` by the app and injected via
  `@EnvironmentObject`. No global singletons for state.
- **Persistence** - Reminders are encoded as JSON and written atomically to
  the Documents directory. Deliberately not using Core Data / SwiftData - for
  a single-user task list the complexity isn't worth it.
- **Notifications** - A reminder schedules one primary `UNCalendarNotificationTrigger`
  at the due time. If the nudge mode is `gentle` or `persistent`, additional
  notifications are queued at `N * interval` offsets with distinct identifiers
  derived from the reminder's UUID. Completing or deleting the reminder cancels
  the whole chain.
- **Deep integration with notification actions** - `NotificationManager` holds a
  weak reference to the store so that tapping "Done" or "Snooze" on a banner
  updates the model directly, no matter which view was on screen.
- **Theme tokens** - All colors, radii and the `cardStyle()` modifier live in
  `Theme.swift` to keep visual noise consistent across views.

## Why these choices for ADHD

| Design choice                    | ADHD reason                                                                 |
|----------------------------------|-----------------------------------------------------------------------------|
| Today view = only today          | Fewer items on screen = less freeze                                         |
| Floating `+` from every tab      | "Capture the thought before it escapes" is the critical 1-second interaction |
| Brain Dump as its own tab        | Separates capture from scheduling, so decisions don't block writing          |
| Nudge modes with repeat          | ADHD users dismiss notifications reflexively; one alert isn't enough         |
| Compassionate nudge copy pool    | Repeat alerts shouldn't feel like a punishment                              |
| Subtasks + auto-complete parent  | Breaks "big scary task" into "one small move"                               |
| Haptics on every toggle          | Physical feedback = dopamine                                                |
| Focus timer next to tasks        | Body-doubling / externalising urgency for task initiation                   |
| Dark, high-contrast palette      | Reduces sensory load; bright colors only where urgency matters              |
| Time-sensitive flag for urgent   | Breaks through iOS Focus modes when it genuinely matters                    |

## License

MIT - do whatever you want, but please don't ship it as-is to the App Store
under a premium price and blame me.
