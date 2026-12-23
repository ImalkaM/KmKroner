//
//  TripEditor.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// The form rows for one trip. Changes go straight into the trip.
struct TripEditor: View {
    @Bindable var trip: Trip
    let onSetTripCount: (Int) -> Void
    let onSave: () -> Void
    let onRemove: () -> Void

    /// What's typed. A copy, so an empty or 0 km never reaches the trip.
    @State private var km: Double?
    @FocusState private var isEditingKm: Bool
    @State private var isConfirmingRemove = false

    init(
        trip: Trip,
        onSetTripCount: @escaping (Int) -> Void,
        onSave: @escaping () -> Void,
        onRemove: @escaping () -> Void
    ) {
        self.trip = trip
        self.onSetTripCount = onSetTripCount
        self.onSave = onSave
        self.onRemove = onRemove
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
        HStack {
            Text("Round trips: \(trip.tripCount)")
            ExtraTripsInfoButton()
                .labelStyle(.iconOnly)
            Spacer()
            // The hidden label is still read by VoiceOver.
            Stepper(
                "Round trips: \(trip.tripCount)",
                value: Binding(get: { trip.tripCount }, set: { onSetTripCount($0) }),
                in: 1...3
            )
            .labelsHidden()
        }
        Toggle("Employer pays for the driving", isOn: $trip.reimbursed)
            .onChange(of: trip.reimbursed) { onSave() }
        if trip.tripCount > 1 {
            reasonButton
        } else {
            TextField("Note (optional)", text: note, axis: .vertical)
                .onChange(of: trip.note) { onSave() }
        }
        Button("Remove trip", role: .destructive) { isConfirmingRemove = true }
            .confirmationDialog("Remove this trip?", isPresented: $isConfirmingRemove, titleVisibility: .visible) {
                Button("Remove trip", role: .destructive, action: onRemove)
            } message: {
                Text("You can’t undo this.")
            }
    }

    /// Extra trips need a note, so it's edited in the sheet, which can't save an empty one.
    private var reasonButton: some View {
        Button {
            onSetTripCount(trip.tripCount)
        } label: {
            if let note = trip.note {
                LabeledContent("Reason", value: note)
            } else {
                Label("Add a reason", systemImage: "exclamationmark.circle")
            }
        }
    }

    /// Keeps the old km if the field is empty or 0.
    private func saveKm() {
        // Removing the trip also closes its field, and then there's nothing to save.
        guard trip.modelContext != nil else { return }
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
