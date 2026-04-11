//
//  AllRemindersView.swift
//  RemindMe
//

import SwiftUI

struct AllRemindersView: View {
    @EnvironmentObject private var store: ReminderStore
    @State private var filter: Filter = .active
    @State private var searchText = ""
    @State private var showBackup = false

    enum Filter: String, CaseIterable, Identifiable {
        case active = "Active"
        case done = "Done"
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Everything")
                            .font(.system(size: 38, weight: .heavy, design: .rounded))
                            .foregroundStyle(Theme.text)
                            .padding(.horizontal, 20)
                            .padding(.top, 12)

                        Picker("Filter", selection: $filter) {
                            ForEach(Filter.allCases) { f in
                                Text(f.rawValue).tag(f)
                            }
                        }
                        .pickerStyle(.segmented)
                        .padding(.horizontal, 20)

                        VStack(spacing: 12) {
                            ForEach(filtered) { reminder in
                                NavigationLink(value: reminder) {
                                    ReminderRow(reminder: reminder)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding(.horizontal, 20)

                        if filtered.isEmpty {
                            emptyState
                        }

                        Spacer(minLength: 160)
                    }
                }
            }
            .searchable(text: $searchText, prompt: "Search reminders")
            .navigationDestination(for: Reminder.self) { reminder in
                ReminderDetailView(reminder: reminder)
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showBackup = true
                    } label: {
                        Image(systemName: "externaldrive.badge.icloud")
                    }
                    .accessibilityLabel("Backup and restore")
                }
            }
            .sheet(isPresented: $showBackup) {
                ImportExportView()
            }
        }
    }

    private var filtered: [Reminder] {
        let base: [Reminder]
        switch filter {
        case .active:
            base = (store.today + store.upcoming).filter { !$0.isDone }
        case .done:
            base = store.completed
        }
        guard !searchText.isEmpty else { return base }
        return base.filter { $0.title.localizedCaseInsensitiveContains(searchText) }
    }

    private var emptyState: some View {
        VStack(spacing: 12) {
            Image(systemName: filter == .active ? "checklist" : "checkmark.seal.fill")
                .font(.system(size: 40))
                .foregroundStyle(Theme.accent)
            Text(filter == .active ? "No active reminders" : "No completed reminders yet")
                .font(.headline)
                .foregroundStyle(Theme.text)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
        .padding(.horizontal, 20)
    }
}

#Preview {
    AllRemindersView()
        .environmentObject(ReminderStore())
        .preferredColorScheme(.dark)
}
