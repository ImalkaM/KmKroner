//
//  LogButton.swift
//  KmKroner
//

import SwiftUI

/// Logs today for one workplace. Once logged, it opens a menu for that trip.
struct LogButton: View {
    let workplace: Workplace
    /// Today's trip, if logged.
    let trip: Trip?
    let onLog: () -> Void
    let onSetTripCount: (Int) -> Void
    let onSetReimbursed: (Bool) -> Void
    let onRemove: () -> Void

    var body: some View {
        if let trip {
            Menu {
                Picker("Round trips", selection: Binding(get: { trip.tripCount }, set: { onSetTripCount($0) })) {
                    Text("1 round trip").tag(1)
                    Text("2 round trips").tag(2)
                    Text("3 round trips").tag(3)
                }
                .pickerStyle(.inline)
                Toggle(
                    "Employer pays for the driving",
                    isOn: Binding(get: { trip.reimbursed }, set: { onSetReimbursed($0) })
                )
                Button("Remove trip", systemImage: "trash", role: .destructive, action: onRemove)
            } label: {
                card
            }
            .buttonStyle(.plain)
        } else {
            Button(action: onLog) { card }
                .buttonStyle(.plain)
                // Says what a tap does; the card alone reads "Esmark, 50,5 km".
                .accessibilityLabel(
                    Text("Log trip to \(workplace.name), \(workplace.roundTripKm, format: .number) kilometres")
                )
        }
    }

    private var card: some View {
        HStack {
            WorkplaceBadge(name: workplace.name, colorTag: workplace.colorTag)
            VStack(alignment: .leading) {
                Text(workplace.name)
                    .font(.headline)
                details
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            Spacer()
            if trip != nil {
                Image(systemName: "checkmark.circle.fill")
                    .font(.title)
                    .foregroundStyle(.green)
                    .accessibilityLabel("Logged today")
            }
        }
        .padding()
        .frame(minHeight: 72)
        .background(.background.secondary, in: .rect(cornerRadius: 16))
    }

    /// "50,5 km", or "2 × 50,5 km" with "Employer pays" below.
    @ViewBuilder
    private var details: some View {
        // A logged trip keeps its own km.
        DistanceText(km: trip?.roundTripKm ?? workplace.roundTripKm, tripCount: trip?.tripCount ?? 1)
        if let trip, trip.reimbursed {
            Text("Employer pays")
        }
    }
}
