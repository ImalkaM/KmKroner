//
//  DayEditorView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// One day's trips. Show it in a sheet.
struct DayEditorView: View {
    let day: Date
    @Query private var trips: [Trip]
    @Environment(\.dismiss) private var dismiss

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
                        row(for: trip)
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
        }
        .presentationDetents([.medium, .large])
    }

    private func row(for trip: Trip) -> some View {
        HStack {
            WorkplaceBadge(name: trip.workplace?.name ?? "", colorTag: trip.workplace?.colorTag ?? "")
            Text(trip.workplace?.name ?? "")
            Spacer()
            DistanceText(km: trip.roundTripKm, tripCount: trip.tripCount)
                .foregroundStyle(.secondary)
        }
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
}

#if DEBUG
#Preview(traits: .sampleData) {
    DayEditorView(day: .now)
}
#endif
