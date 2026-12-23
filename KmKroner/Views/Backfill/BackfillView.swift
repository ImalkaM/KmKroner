//
//  BackfillView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Chooses many past days for one workplace. Show it in a sheet.
struct BackfillView: View {
    @State var model: BackfillViewModel
    let onAdd: (Backfill) -> Void
    @Query(sort: \Workplace.name) private var workplaces: [Workplace]
    @Environment(\.dismiss) private var dismiss

    private var active: [Workplace] { workplaces.filter { !$0.isArchived } }
    private var archived: [Workplace] { workplaces.filter { $0.isArchived } }

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Workplace", selection: $model.workplace) {
                        Text("Choose").tag(nil as Workplace?)
                        ForEach(active) { workplace in option(workplace) }
                        if !archived.isEmpty {
                            Section("Archived") {
                                ForEach(archived) { workplace in option(workplace) }
                            }
                        }
                    }
                }
                Section {
                    DatePicker("From", selection: $model.startDate, in: ...model.endDate, displayedComponents: .date)
                    DatePicker("To", selection: $model.endDate, in: model.startDate...Date.now, displayedComponents: .date)
                }
                // Danish days, even when the phone is set to another time zone.
                .environment(\.timeZone, DayCalendar.copenhagen.calendar.timeZone)
                .environment(\.calendar, DayCalendar.copenhagen.calendar)
                Section("Weekdays") {
                    WeekdayPicker(selection: $model.weekdays)
                }
                if let movedHomeOn = model.movedHomeOn {
                    Section {
                        Label(
                            "You moved home on \(DayCalendar.copenhagen.dayText(movedHomeOn)). If the km was different before that, add those days separately, with the workplace's km set to the old distance.",
                            systemImage: "exclamationmark.triangle"
                        )
                        .font(.subheadline)
                    }
                }
                if let workplace = model.workplace, let preview = model.preview {
                    Section {
                        LabeledContent("Days to add", value: preview.inserted, format: .number)
                        LabeledContent("Already logged", value: preview.skipped, format: .number)
                        LabeledContent("Km per round trip", value: workplace.roundTripKm, format: .number)
                    } footer: {
                        Text("Days that are already logged stay as they are.")
                    }
                }
            }
            .navigationTitle("Add past days")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Add") {
                        if let backfill = model.add() {
                            onAdd(backfill)
                            dismiss()
                        }
                    }
                    .disabled(!model.canAdd)
                }
            }
            .saveErrorAlert($model.errorMessage)
            .onAppear {
                // With only one workplace there's nothing to choose.
                if model.workplace == nil && active.count == 1 {
                    model.workplace = active[0]
                }
            }
        }
    }

    private func option(_ workplace: Workplace) -> some View {
        Text(workplace.name).tag(workplace as Workplace?)
    }
}
