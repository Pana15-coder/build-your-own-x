//
//  ImportExportView.swift
//  RemindMe
//

import SwiftUI
import UniformTypeIdentifiers

/// Simple JSON backup / restore. No cloud, no accounts - users own their data.
struct ImportExportView: View {
    @EnvironmentObject private var store: ReminderStore
    @Environment(\.dismiss) private var dismiss
    @State private var showExporter = false
    @State private var showImporter = false
    @State private var exportDocument: RemindersDocument?
    @State private var importError: String?

    var body: some View {
        NavigationStack {
            ZStack {
                Theme.background.ignoresSafeArea()
                VStack(spacing: 20) {
                    header

                    card(
                        icon: "square.and.arrow.up.fill",
                        title: "Export",
                        subtitle: "Save all reminders as a JSON file you can back up anywhere."
                    ) {
                        exportDocument = RemindersDocument(reminders: store.reminders)
                        showExporter = true
                    }

                    card(
                        icon: "square.and.arrow.down.fill",
                        title: "Import",
                        subtitle: "Merge reminders from a previously exported JSON file."
                    ) {
                        showImporter = true
                    }

                    if let importError {
                        Text(importError)
                            .font(.footnote)
                            .foregroundStyle(Theme.danger)
                            .padding()
                    }

                    Spacer()
                }
                .padding(20)
            }
            .navigationTitle("Backup")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .fileExporter(
                isPresented: $showExporter,
                document: exportDocument,
                contentType: .json,
                defaultFilename: "remindme-backup-\(Self.dateStamp()).json"
            ) { result in
                if case .failure(let err) = result {
                    importError = "Export failed: \(err.localizedDescription)"
                }
            }
            .fileImporter(
                isPresented: $showImporter,
                allowedContentTypes: [.json],
                allowsMultipleSelection: false
            ) { result in
                handleImport(result)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Your data, your backup")
                .font(.system(size: 24, weight: .heavy, design: .rounded))
                .foregroundStyle(Theme.text)
            Text("Reminders are stored locally on this device.")
                .font(.subheadline)
                .foregroundStyle(Theme.subtleText)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func card(icon: String, title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 14) {
                Image(systemName: icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(Theme.accent)
                    .frame(width: 40)
                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Theme.text)
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundStyle(Theme.subtleText)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .foregroundStyle(Theme.subtleText)
            }
            .cardStyle()
        }
        .buttonStyle(.plain)
    }

    private func handleImport(_ result: Result<[URL], Error>) {
        switch result {
        case .failure(let err):
            importError = err.localizedDescription
        case .success(let urls):
            guard let url = urls.first else { return }
            let needsStop = url.startAccessingSecurityScopedResource()
            defer { if needsStop { url.stopAccessingSecurityScopedResource() } }
            do {
                let data = try Data(contentsOf: url)
                let imported = try JSONDecoder().decode([Reminder].self, from: data)
                // Merge: drop any incoming item whose id already exists.
                let existingIDs = Set(store.reminders.map(\.id))
                for r in imported where !existingIDs.contains(r.id) {
                    store.add(r)
                }
                HapticManager.success()
                importError = nil
                dismiss()
            } catch {
                importError = "Couldn't read that file: \(error.localizedDescription)"
                HapticManager.warning()
            }
        }
    }

    private static func dateStamp() -> String {
        let f = DateFormatter()
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: Date())
    }
}

/// FileDocument wrapper so SwiftUI's `fileExporter` can stream JSON to disk.
struct RemindersDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json] }
    var reminders: [Reminder]

    init(reminders: [Reminder]) {
        self.reminders = reminders
    }

    init(configuration: ReadConfiguration) throws {
        guard let data = configuration.file.regularFileContents else {
            throw CocoaError(.fileReadCorruptFile)
        }
        self.reminders = try JSONDecoder().decode([Reminder].self, from: data)
    }

    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        let data = try encoder.encode(reminders)
        return FileWrapper(regularFileWithContents: data)
    }
}
