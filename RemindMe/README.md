# Remind Me

An iOS reminder app designed for ADHD brains. Built with SwiftUI for iOS 17+.

Remind Me exists because regular reminder apps assume you'll remember to look at
them. ADHD doesn't work that way. This app leans on bright colors, low friction
capture, persistent nudges, task chunking and a built-in focus timer.

## Features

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

## Project layout

```
RemindMe/
|-- RemindMe.xcodeproj/           # Xcode project
|-- RemindMe/
|   |-- RemindMeApp.swift         # @main entry point
|   |-- ContentView.swift         # Root TabView + floating capture button
|   |-- Models/
|   |   |-- Reminder.swift        # Reminder, Priority, NudgeMode, Subtask
|   |   |-- ReminderStore.swift   # @MainActor ObservableObject, JSON persistence
|   |-- Managers/
|   |   |-- NotificationManager.swift  # UNUserNotificationCenter + nudge chains
|   |   |-- HapticManager.swift        # Tiny wrapper around UIFeedbackGenerator
|   |-- Theme/
|   |   |-- Theme.swift           # Color palette + CardBackground modifier
|   |-- Views/
|   |   |-- TodayView.swift
|   |   |-- AllRemindersView.swift
|   |   |-- BrainDumpView.swift
|   |   |-- FocusTimerView.swift
|   |   |-- AddReminderView.swift
|   |   |-- ReminderDetailView.swift
|   |   |-- Components/
|   |       |-- ReminderRow.swift
|   |-- Assets.xcassets/
|   |-- Info.plist
|   |-- Preview Content/
```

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
