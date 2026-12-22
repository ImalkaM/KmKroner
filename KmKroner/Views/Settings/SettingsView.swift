//
//  SettingsView.swift
//  KmKroner
//

import SwiftUI

/// Placeholder for settings (home address, workplaces, etc.).
struct SettingsView: View {
    #if DEBUG
    // Temporary way to reach address search; the home screen (T2.3a) replaces it.
    @State private var isTryingSearch = false
    @State private var searchOutcome = "Nothing picked"
    #endif

    var body: some View {
        NavigationStack {
            List {
                Section("About") {
                    LabeledContent("Version", value: Bundle.main.appVersion)
                }
                #if DEBUG
                Section("Debug") {
                    Button("Try address search") { isTryingSearch = true }
                    Text(searchOutcome)
                }
                #endif
            }
            .navigationTitle("Settings")
            #if DEBUG
            .sheet(isPresented: $isTryingSearch) {
                AddressSearchView(
                    onPick: { searchOutcome = "\($0.formattedAddress) (\($0.latitude), \($0.longitude))" },
                    onEnterManually: { searchOutcome = "Manual km chosen" }
                )
            }
            #endif
        }
    }
}

private extension Bundle {
    /// The app's marketing version, e.g. "1.0".
    var appVersion: String {
        infoDictionary?["CFBundleShortVersionString"] as? String ?? "–"
    }
}

#Preview {
    SettingsView()
}
