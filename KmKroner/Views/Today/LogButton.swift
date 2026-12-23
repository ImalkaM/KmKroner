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
    let onRemove: () -> Void

    var body: some View {
        if trip == nil {
            Button(action: onLog) { card }
                .buttonStyle(.plain)
        } else {
            Menu {
                Button("Remove trip", systemImage: "trash", role: .destructive, action: onRemove)
            } label: {
                card
            }
            .buttonStyle(.plain)
        }
    }

    private var card: some View {
        HStack {
            WorkplaceBadge(name: workplace.name, colorTag: workplace.colorTag)
            VStack(alignment: .leading) {
                Text(workplace.name)
                    .font(.headline)
                // A logged trip keeps its own km.
                Text("\(trip?.roundTripKm ?? workplace.roundTripKm, format: .number) km")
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
}
