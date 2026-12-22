//
//  WorkplaceListView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Lists the workplaces the user drives to, and the ones they have archived.
struct WorkplaceListView: View {
    @Query(sort: \Workplace.name) private var workplaces: [Workplace]
    #if DEBUG
    @Environment(WorkplaceStore.self) private var store
    @Environment(TripStore.self) private var trips
    #endif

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
                    description: Text("The places you drive to for work will show here.")
                )
            }
        }
        .navigationTitle("Workplaces")
        #if DEBUG
        .toolbar { Button("Add samples") { addSamples() } }
        #endif
    }

    private func row(for workplace: Workplace) -> some View {
        HStack {
            WorkplaceBadge(name: workplace.name, colorTag: workplace.colorTag)
            Text(workplace.name)
            Spacer()
            Text("\(workplace.roundTripKm, format: .number) km")
                .foregroundStyle(.secondary)
        }
    }

    #if DEBUG
    /// Temporary, until the form (T2.4b) can add workplaces: one with a trip and one without.
    private func addSamples() {
        let esmark = Workplace(name: "Esmark", roundTripKm: 42.6, colorTag: "blue")
        let wolt = Workplace(name: "Wolt Courier", roundTripKm: 18, colorTag: "teal")
        try? store.add(esmark)
        try? store.add(wolt)
        _ = try? trips.logTrip(workplace: esmark, on: .now)
    }
    #endif
}

#if DEBUG
#Preview(traits: .sampleData) {
    NavigationStack { WorkplaceListView() }
}
#endif
