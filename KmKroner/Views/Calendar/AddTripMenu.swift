//
//  AddTripMenu.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Offers the workplaces that don't have a trip on the day yet.
struct AddTripMenu: View {
    /// The day's trips.
    let trips: [Trip]
    let onAdd: (Workplace) -> Void
    @Query(sort: \Workplace.name) private var workplaces: [Workplace]

    private var available: [Workplace] {
        let loggedIDs = trips.map { $0.workplace?.id }
        return workplaces.filter { !loggedIDs.contains($0.id) }
    }

    var body: some View {
        let active = available.filter { !$0.isArchived }
        let archived = available.filter { $0.isArchived }
        Menu("Add trip", systemImage: "plus") {
            ForEach(active) { workplace in button(for: workplace) }
            // A forgotten day can be from a job you've since left.
            if !archived.isEmpty {
                Section("Archived") {
                    ForEach(archived) { workplace in button(for: workplace) }
                }
            }
        }
        // Otherwise a menu that opens upwards starts with the archived ones.
        .menuOrder(.fixed)
        .disabled(available.isEmpty)
    }

    private func button(for workplace: Workplace) -> some View {
        Button(workplace.name) { onAdd(workplace) }
    }
}
