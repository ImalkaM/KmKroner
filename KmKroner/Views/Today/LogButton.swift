//
//  LogButton.swift
//  KmKroner
//

import SwiftUI

/// Logs today for one workplace; shows a checkmark once logged.
struct LogButton: View {
    let workplace: Workplace
    let isLogged: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                WorkplaceBadge(name: workplace.name, colorTag: workplace.colorTag)
                VStack(alignment: .leading) {
                    Text(workplace.name)
                        .font(.headline)
                    Text("\(workplace.roundTripKm, format: .number) km")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                Spacer()
                if isLogged {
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
        .buttonStyle(.plain)
    }
}
