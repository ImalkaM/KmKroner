//
//  AddressSearchResults.swift
//  KmKroner
//

import SwiftUI

/// Draws one search phase. Takes plain values, so previews need no network.
struct AddressSearchResults: View {
    let phase: AddressSearch.Phase
    let onSelect: (AddressSuggestion) -> Void
    let onConfirm: (PickedAddress) -> Void
    let onSearchAgain: () -> Void
    let onRetry: () -> Void
    let onEnterManually: (() -> Void)?

    var body: some View {
        switch phase {
        case .idle:
            ContentUnavailableView(
                "Search for an address",
                systemImage: "magnifyingglass",
                description: Text("Type a street, number and city.")
            )
        case .searching, .resolving:
            ProgressView()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
        case .results(let suggestions):
            List(suggestions) { suggestion in
                Button { onSelect(suggestion) } label: { row(for: suggestion) }
                    .foregroundStyle(.primary)
            }
        case .noMatch:
            ContentUnavailableView {
                Label("No address found", systemImage: "mappin.slash")
            } description: {
                Text("Check the spelling, or add the city.")
            } actions: {
                manualButton
            }
        case .failed:
            ContentUnavailableView {
                Label("Can’t search right now", systemImage: "wifi.slash")
            } description: {
                Text("Check your internet connection and try again.")
            } actions: {
                Button("Try again", action: onRetry)
                    .buttonStyle(.borderedProminent)
                manualButton
            }
        case .picked(let address):
            // Shown before saving: MapKit can swap "1" for the nearest number it knows, "1A".
            List {
                Section("Is this the right address?") {
                    Label(address.formattedAddress, systemImage: "mappin.and.ellipse")
                }
                Section {
                    Button("Use this address") { onConfirm(address) }
                    Button("Search again", action: onSearchAgain)
                }
            }
        }
    }

    private func row(for suggestion: AddressSuggestion) -> some View {
        VStack(alignment: .leading) {
            Text(suggestion.title)
            Text(suggestion.subtitle)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    @ViewBuilder
    private var manualButton: some View {
        if let onEnterManually {
            Button("Enter km manually", action: onEnterManually)
        }
    }
}

#if DEBUG
/// The results with do-nothing actions, for previews.
private func sampleResults(_ phase: AddressSearch.Phase) -> some View {
    AddressSearchResults(
        phase: phase, onSelect: { _ in }, onConfirm: { _ in },
        onSearchAgain: {}, onRetry: {}, onEnterManually: {}
    )
}

#Preview("Results") {
    sampleResults(.results([
        AddressSuggestion(title: "Vestergade", subtitle: "5000 Odense C, Danmark"),
        AddressSuggestion(title: "Vestergade", subtitle: "8000 Aarhus C, Danmark"),
    ]))
}

#Preview("Empty") { sampleResults(.idle) }
#Preview("No match") { sampleResults(.noMatch) }
#Preview("Offline") { sampleResults(.failed) }
#endif
