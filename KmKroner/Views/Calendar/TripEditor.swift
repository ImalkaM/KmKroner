//
//  TripEditor.swift
//  KmKroner
//

import SwiftUI

/// The form rows for one trip. Changes go straight into the trip.
struct TripEditor: View {
    @Bindable var trip: Trip
    let onSetTripCount: (Int) -> Void
    let onSave: () -> Void

    /// What's typed. A copy, so an empty or 0 km never reaches the trip.
    @State private var km: Double?
    @FocusState private var isEditingKm: Bool

    init(trip: Trip, onSetTripCount: @escaping (Int) -> Void, onSave: @escaping () -> Void) {
        self.trip = trip
        self.onSetTripCount = onSetTripCount
        self.onSave = onSave
        _km = State(initialValue: trip.roundTripKm)
    }

    var body: some View {
        HStack {
            WorkplaceBadge(name: trip.workplace?.name ?? "", colorTag: trip.workplace?.colorTag ?? "")
            Text(trip.workplace?.name ?? "")
                .font(.headline)
        }
        HStack {
            Text("Km per round trip")
            TextField("0", value: $km, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .focused($isEditingKm)
        }
        // Not on every key: deleting "18" would save 1 km on the way.
        .onChange(of: isEditingKm) {
            if !isEditingKm { saveKm() }
        }
        // Closing the sheet while still typing.
        .onDisappear { saveKm() }
        Stepper(
            "Round trips: \(trip.tripCount)",
            value: Binding(get: { trip.tripCount }, set: { onSetTripCount($0) }),
            in: 1...3
        )
        Toggle("Employer pays for the driving", isOn: $trip.reimbursed)
            .onChange(of: trip.reimbursed) { onSave() }
        TextField("Note (optional)", text: note, axis: .vertical)
            .onChange(of: trip.note) { onSave() }
    }

    /// Keeps the old km if the field is empty or 0.
    private func saveKm() {
        guard let km, km > 0 else {
            km = trip.roundTripKm
            return
        }
        guard km != trip.roundTripKm else { return }
        trip.roundTripKm = km
        onSave()
    }

    /// A text field needs a `String`; an empty note is stored as none.
    private var note: Binding<String> {
        Binding(
            get: { trip.note ?? "" },
            set: { trip.note = $0.isEmpty ? nil : $0 }
        )
    }
}
