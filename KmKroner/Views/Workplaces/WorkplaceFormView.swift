//
//  WorkplaceFormView.swift
//  KmKroner
//

import SwiftUI

/// The form for adding or editing a workplace. Show it in a sheet.
struct WorkplaceFormView: View {
    @State var model: WorkplaceFormViewModel
    @State private var isPickingAddress = false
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
                Section("Address") {
                    Button(model.addressText.isEmpty ? "Find address" : model.addressText) {
                        isPickingAddress = true
                    }
                }
                Section {
                    HStack {
                        Text("Round trip")
                        TextField("0", value: $model.roundTripKm, format: .number)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text("km")
                    }
                    Picker("Km from", selection: $model.distanceSource) {
                        // Only the app can measure a route, so the user can't choose it here.
                        if model.distanceSource == .route {
                            Text("Measured route").tag(DistanceSource.route)
                        }
                        Text("My own number").tag(DistanceSource.manual)
                        Text("SKAT’s calculator").tag(DistanceSource.skat)
                    }
                    Picker("Toll bridge", selection: $model.bridge) {
                        Text("None").tag(nil as Bridge?)
                        ForEach(Bridge.allCases, id: \.self) { bridge in
                            Text(bridge.name).tag(bridge as Bridge?)
                        }
                    }
                } footer: {
                    Text("From home to work and back again.")
                }
                Section {
                    Toggle("Employer pays for the driving", isOn: $model.employerPays)
                } footer: {
                    Text("You can’t get a deduction for trips your employer pays for.")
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
            .sheet(isPresented: $isPickingAddress) {
                // Entering km by hand needs no extra work: the km field is already on this form.
                AddressSearchView(onPick: { address in Task { await model.pickAddress(address) } }, onEnterManually: {})
            }
        }
    }
}
