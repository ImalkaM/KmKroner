//
//  WorkplaceFormView.swift
//  KmKroner
//

import SwiftUI

/// Adds or edits a workplace. Show it in a sheet.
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
                Section {
                    Button(model.addressText.isEmpty ? "Find address" : model.addressText) {
                        isPickingAddress = true
                    }
                } header: {
                    Text("Address")
                } footer: {
                    if model.changesAddressOfTrips {
                        Text("Days you’ve already logged get this address too. If the workplace has moved, tap Cancel and add it as a new workplace instead.")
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
                    Button {
                        Task { await model.measureRoute() }
                    } label: {
                        HStack {
                            Text("Measure route")
                            Spacer()
                            if model.isMeasuring { ProgressView() }
                        }
                    }
                    .disabled(!model.canMeasure)
                    if let measuringError = model.measuringError {
                        Text(measuringError)
                            .foregroundStyle(.red)
                    }
                    Picker("Km from", selection: $model.distanceSource) {
                        // Only the app can measure a route.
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
                    if model.hasHome {
                        Text("From home to work and back again.")
                    } else {
                        Text("Set your home address in Settings to measure the route.")
                    }
                }
                if model.canChangeEarlierTrips {
                    Section {
                        Toggle("Also change earlier trips", isOn: $model.changesEarlierTrips)
                        if model.changesEarlierTrips {
                            DatePicker(
                                "From",
                                selection: $model.changeTripsFrom,
                                in: ...Date.now,
                                displayedComponents: .date
                            )
                            // Danish days, even when the phone is set to another time zone.
                            .environment(\.timeZone, DayCalendar.copenhagen.calendar.timeZone)
                            .environment(\.calendar, DayCalendar.copenhagen.calendar)
                            LabeledContent("Trips that will change", value: model.earlierTripCount, format: .number)
                        }
                    } footer: {
                        Text("When this is off, only new trips get the new km.")
                    }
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
            // So the km always fits the address shown.
            .disabled(model.isMeasuring)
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
                AddressSearchView(onPick: { address in Task { await model.pickAddress(address) } }, onEnterManually: {})
            }
        }
    }
}
