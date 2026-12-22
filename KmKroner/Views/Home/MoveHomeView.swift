//
//  MoveHomeView.swift
//  KmKroner
//

import SwiftUI

/// The form for setting a home, or changing it after a move. Show it in a sheet.
struct MoveHomeView: View {
    @State var model: MoveHomeViewModel
    @State private var isPickingAddress = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Button(model.address?.formattedAddress ?? "Find address") {
                        isPickingAddress = true
                    }
                    DatePicker(
                        "Living here since",
                        selection: $model.moveDate,
                        in: ...Date.now,
                        displayedComponents: .date
                    )
                    // Danish days, even when the phone is set to another time zone.
                    .environment(\.timeZone, DayCalendar.copenhagen.calendar.timeZone)
                    .environment(\.calendar, DayCalendar.copenhagen.calendar)
                }
                if let errorMessage = model.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle("Set home")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        if model.save() { dismiss() }
                    }
                    .disabled(!model.canSave)
                }
            }
            .sheet(isPresented: $isPickingAddress) {
                AddressSearchView(onPick: { address in model.address = address })
            }
        }
    }
}
