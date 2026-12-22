//
//  WorkplaceFormView.swift
//  KmKroner
//

import SwiftUI

/// The form for adding or editing a workplace. Show it in a sheet.
struct WorkplaceFormView: View {
    @State var model: WorkplaceFormViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    HStack {
                        WorkplaceBadge(name: model.name, colorTag: model.color.rawValue)
                        TextField("Name", text: $model.name)
                    }
                    TextField("Employer (optional)", text: $model.employer)
                }
                Section {
                    HStack {
                        Text("Round trip")
                        TextField("0", value: $model.roundTripKm, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("km")
                    }
                } footer: {
                    Text("From home to work and back again.")
                }
                Section("Colour") {
                    WorkplaceColorPicker(selection: $model.color)
                }
                if let errorMessage = model.errorMessage {
                    Text(errorMessage)
                        .foregroundStyle(.red)
                }
            }
            .navigationTitle(model.isNew ? "Add workplace" : "Edit workplace")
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
        }
    }
}
