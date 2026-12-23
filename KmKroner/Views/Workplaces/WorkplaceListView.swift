//
//  WorkplaceListView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

struct WorkplaceListView: View {
    // Animated, or "Bring back" leaves the row stuck over the header.
    @Query(sort: \Workplace.name, animation: .default) private var workplaces: [Workplace]
    @Environment(WorkplaceStore.self) private var store
    @Environment(HomeStore.self) private var homes
    @State private var isShowingError = false
    @State private var errorMessage = ""
    @State private var isAdding = false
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
        // Otherwise the button text is blue.
        .tint(.primary)
        // No full swipe, to avoid accidents.
        .swipeActions(allowsFullSwipe: false) {
            if workplace.isArchived {
                Button("Bring back") { save { try store.unarchive(workplace) } }
                    .tint(.blue)
            } else {
                Button("Archive") { save { try store.archive(workplace) } }
                    .tint(.orange)
            }
            // Trips are history for SKAT, so those can only be archived.
            if workplace.trips?.isEmpty ?? true {
                Button("Delete", role: .destructive) { save { try store.delete(workplace) } }
            }
        }
    }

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
