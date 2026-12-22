//
//  SettingsView.swift
//  KmKroner
//

import SwiftUI

/// Placeholder for settings (home address, workplaces, etc.).
struct SettingsView: View {
    /// The screens Settings can open.
    enum Destination {
        case home
    }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    NavigationLink("Home address", value: Destination.home)
                }
                Section("About") {
                    LabeledContent("Version", value: Bundle.main.appVersion)
                }
                #if DEBUG
                Section("Debug") {
                    NavigationLink("Try a route") { RouteTryoutView() }
                }
                #endif
            }
            .navigationTitle("Settings")
            .navigationDestination(for: Destination.self) { destination in
                switch destination {
                case .home: HomeAddressView()
                }
            }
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
