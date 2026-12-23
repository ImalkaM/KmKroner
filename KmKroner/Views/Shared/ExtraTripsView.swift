//
//  ExtraTripsView.swift
//  KmKroner
//

import SwiftUI

/// A trip about to get 2 or 3 round trips, once there's a note.
struct ExtraTrips: Identifiable {
    let trip: Trip
    let count: Int

    var id: UUID { trip.id }
}

/// Asks why there was more than one round trip that day, then saves.
struct ExtraTripsView: View {
    let extraTrips: ExtraTrips
    @Environment(TripStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @State private var note: String
    @State private var errorMessage: String?
    @FocusState private var isEditing: Bool

    init(extraTrips: ExtraTrips) {
        self.extraTrips = extraTrips
        _note = State(initialValue: extraTrips.trip.note ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("For example: Split shift, 4 h break", text: $note, axis: .vertical)
                        .focused($isEditing)
                } header: {
                    Text("Why \(extraTrips.count) round trips?")
                } footer: {
                    Text("Extra trips need a reason, in case SKAT asks.")
                }
                Section {
                    ExtraTripsInfoButton()
                }
            }
            .navigationTitle(extraTrips.trip.workplace?.name ?? "")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save", action: save)
                        .disabled(note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                }
            }
            .onAppear { isEditing = true }
            .saveErrorAlert($errorMessage)
        }
        .presentationDetents([.medium, .large])
    }

    private func save() {
        do {
            try store.setTripCount(extraTrips.count, note: note, for: extraTrips.trip)
            dismiss()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
