//
//  DayEditorView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// One day's trips, to look at or correct. Show it in a sheet.
struct DayEditorView: View {
    let day: Date
    @Query private var trips: [Trip]
    @Environment(TripStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var isShowingError = false
    @State private var errorMessage = ""

    init(day: Date) {
        self.day = day
        let dayKey = DayCalendar.copenhagen.dayKey(day)
        _trips = Query(filter: #Predicate { $0.dayKey == dayKey }, sort: \.createdAt)
    }

    var body: some View {
        NavigationStack {
            Form {
                ForEach(trips) { trip in
                    Section {
                        TripEditor(
                            trip: trip,
                            onSetTripCount: { count in save { try store.setTripCount(count, for: trip) } },
                            onSave: { save { try store.save() } },
                            onRemove: { save { try store.delete(trip) } }
                        )
                    }
                }
                if !trips.isEmpty { totals }
            }
            .overlay {
                if trips.isEmpty {
                    ContentUnavailableView("No trips this day", systemImage: "car")
                }
            }
            .navigationTitle(DayCalendar.copenhagen.dayText(day))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .alert("Couldn’t save the change", isPresented: $isShowingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
        .presentationDetents([.medium, .large])
    }

    private var totals: some View {
        Section {
            LabeledContent("Total") {
                Text("\(trips.reduce(0) { $0 + $1.totalKm }, format: .number) km")
            }
            let crossings = trips.reduce(0) { $0 + $1.bridgePassages }
            if crossings > 0 {
                LabeledContent("Bridge crossings", value: crossings, format: .number)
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
    DayEditorView(day: .now)
}
#endif
