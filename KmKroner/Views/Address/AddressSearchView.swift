//
//  AddressSearchView.swift
//  KmKroner
//

import SwiftUI

/// Finds a Danish address and hands it back. Show it in a sheet; it saves nothing itself.
struct AddressSearchView: View {
    /// Called with the address the user confirmed.
    let onPick: (PickedAddress) -> Void
    /// Called when the user gives up on search. `nil` hides the option, e.g. for a home.
    var onEnterManually: (() -> Void)?

    @State private var search = AddressSearch()
    @State private var isSearchActive = true
    @FocusState private var isKeyboardUp: Bool
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            AddressSearchResults(
                phase: search.phase,
                onSelect: { suggestion in
                    // Only hides the keyboard. Ending the search would clear the text.
                    isKeyboardUp = false
                    Task { await search.pick(suggestion) }
                },
                onConfirm: { address in
                    onPick(address)
                    dismiss()
                },
                onSearchAgain: search.searchAgain,
                onRetry: search.retry,
                onEnterManually: onEnterManually.map { enterManually in
                    {
                        enterManually()
                        dismiss()
                    }
                }
            )
            .navigationTitle("Find address")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(
                text: $search.query,
                isPresented: $isSearchActive,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Street, number and city"
            )
            .searchFocused($isKeyboardUp)
            .autocorrectionDisabled()
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
            }
        }
    }
}

#Preview {
    AddressSearchView(onPick: { _ in }, onEnterManually: {})
}
