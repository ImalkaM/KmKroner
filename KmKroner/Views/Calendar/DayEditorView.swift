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
    /// Set while asking why there were extra trips.
    @State private var extraTrips: ExtraTrips?
    @State private var errorMessage: String?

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
                            onSetTripCount: { setTripCount($0, for: trip) },
                            onSave: { save { try store.save() } },
                            onRemove: { save { try store.delete(trip) } }
                        )
                    }
                }
                if store.asksWentHome(for: trips) {
                    Section {
                        WentHomeQuestion(answer: store.wentHomeBetween(trips)) { answer in
                            save { try store.setWentHomeBetween(answer, for: trips) }
                        }
                    }
                }
                if !trips.isEmpty { totals }
            }
            .overlay {
                if trips.isEmpty {
                    ContentUnavailableView {
                        Label("No trips this day", systemImage: "car")
                    } actions: {
                        addTripMenu
                            .buttonStyle(.borderedProminent)
                            .controlSize(.large)
                    }
                }
            }
            .navigationTitle(DayCalendar.copenhagen.dayText(day))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !trips.isEmpty {
                    ToolbarItem(placement: .topBarLeading) { addTripMenu }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .sheet(item: $extraTrips) { ExtraTripsView(extraTrips: $0) }
            .saveErrorAlert($errorMessage)
        }
        .presentationDetents([.medium, .large])
    }

    private var addTripMenu: some View {
        AddTripMenu(trips: trips) { workplace in
            save { try store.logTrip(workplace: workplace, on: day, createdVia: .calendar) }
        }
    }

    private var totals: some View {
        Section {
            LabeledContent("Total") {
                if store.asksWentHome(for: trips) && store.wentHomeBetween(trips) == false {
                    Text("TastSelv fills in the km")
                } else {
                    Text("\(trips.reduce(0) { $0 + $1.totalKm }, format: .number) km")
                }
            }
            let crossings = trips.reduce(0) { $0 + $1.bridgePassages }
            if crossings > 0 {
                LabeledContent("Bridge crossings", value: crossings, format: .number)
            }
        }
    }

    private func setTripCount(_ count: Int, for trip: Trip) {
        if count > 1 {
            extraTrips = ExtraTrips(trip: trip, count: count)
        } else {
            save { try store.setTripCount(count, note: trip.note ?? "", for: trip) }
        }
    }

    private func save(_ change: () throws -> Void) {
        do {
            try change()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    DayEditorView(day: .now)
}
#endif
