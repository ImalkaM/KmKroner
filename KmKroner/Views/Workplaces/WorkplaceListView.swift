//
//  WorkplaceListView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Lists the workplaces the user drives to, and the ones they have archived.
struct WorkplaceListView: View {
    // Animated, or a row being brought back gets stuck over the "Archived" header for a moment.
    @Query(sort: \Workplace.name, animation: .default) private var workplaces: [Workplace]
    @Environment(WorkplaceStore.self) private var store
    @Environment(HomeStore.self) private var homes
    @State private var isShowingError = false
    @State private var errorMessage = ""
    @State private var isAdding = false
    /// The workplace whose form is open, or `nil` when none is.
    @State private var editing: Workplace?

    private var active: [Workplace] { workplaces.filter { !$0.isArchived } }
    private var archived: [Workplace] { workplaces.filter { $0.isArchived } }

    var body: some View {
        List {
            if !active.isEmpty {
                Section("Active") {
                    ForEach(active) { workplace in row(for: workplace) }
                }
            }
            if !archived.isEmpty {
                Section("Archived") {
                    ForEach(archived) { workplace in row(for: workplace) }
                }
            }
        }
        .overlay {
            if workplaces.isEmpty {
                ContentUnavailableView(
                    "No workplaces yet",
                    systemImage: "building.2",
                    description: Text("Tap + to add a place you drive to for work.")
                )
            }
        }
        .navigationTitle("Workplaces")
        .alert("Couldn’t save the change", isPresented: $isShowingError) {
            Button("OK") {}
        } message: {
            Text(errorMessage)
        }
        .toolbar {
            Button("Add workplace", systemImage: "plus") { isAdding = true }
        }
        .sheet(isPresented: $isAdding) {
            WorkplaceFormView(model: WorkplaceFormViewModel(store: store, homes: homes))
        }
        .sheet(item: $editing) { workplace in
            WorkplaceFormView(
                model: WorkplaceFormViewModel(store: store, homes: homes, workplace: workplace)
            )
        }
    }

    private func row(for workplace: Workplace) -> some View {
        Button { editing = workplace } label: {
            HStack {
                WorkplaceBadge(name: workplace.name, colorTag: workplace.colorTag)
                Text(workplace.name)
                Spacer()
                Text("\(workplace.roundTripKm, format: .number) km")
                    .foregroundStyle(.secondary)
            }
        }
        // Buttons draw their text in blue; this keeps it looking like a normal row.
        .tint(.primary)
        // No full swipe, so a quick swipe can't archive or delete by accident.
        .swipeActions(allowsFullSwipe: false) {
            if workplace.isArchived {
                Button("Bring back") { save { try store.unarchive(workplace) } }
                    .tint(.blue)
            } else {
                Button("Archive") { save { try store.archive(workplace) } }
                    .tint(.orange)
            }
            // With trips it can only be archived, so the history for SKAT stays.
            if workplace.trips?.isEmpty ?? true {
                Button("Delete", role: .destructive) { save { try store.delete(workplace) } }
            }
        }
    }

    /// Runs a change, and shows an alert if it fails.
    private func save(_ change: () throws -> Void) {
        do {
            try change()
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    NavigationStack { WorkplaceListView() }
}
#endif
