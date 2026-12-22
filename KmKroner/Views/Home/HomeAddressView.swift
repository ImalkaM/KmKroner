//
//  HomeAddressView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Shows where the user lives now, and where they lived before.
struct HomeAddressView: View {
    @Query(sort: \HomeAddress.validFrom, order: .reverse) private var homes: [HomeAddress]
    @Environment(HomeStore.self) private var store
    @State private var isSettingHome = false

    private var currentHomes: [HomeAddress] { homes.filter { $0.isCurrent } }
    private var earlierHomes: [HomeAddress] { homes.filter { !$0.isCurrent } }

    var body: some View {
        List {
            if !currentHomes.isEmpty {
                Section("Current home") {
                    ForEach(currentHomes) { home in row(for: home) }
                }
            }
            if !earlierHomes.isEmpty {
                Section("Earlier homes") {
                    ForEach(earlierHomes) { home in row(for: home) }
                }
            }
        }
        .overlay {
            if homes.isEmpty {
                ContentUnavailableView(
                    "No home address yet",
                    systemImage: "house",
                    description: Text("The distance to work is measured from your home.")
                )
            }
        }
        .navigationTitle("Home address")
        .toolbar {
            Button(homes.isEmpty ? "Set home" : "I moved") { isSettingHome = true }
        }
        .sheet(isPresented: $isSettingHome) {
            MoveHomeView(model: MoveHomeViewModel(store: store, isFirstHome: homes.isEmpty))
        }
    }

    private func row(for home: HomeAddress) -> some View {
        VStack(alignment: .leading) {
            Text(home.formattedAddress)
            Text(periodText(for: home))
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
    }

    /// E.g. "1 Jan 2025 – 31 Jul 2026", or "Since 1 Aug 2026" for the current home.
    private func periodText(for home: HomeAddress) -> String {
        let calendar = DayCalendar.copenhagen
        let firstDay = calendar.dayText(home.validFrom)
        guard let validTo = home.validTo else { return "Since \(firstDay)" }
        // `validTo` is the first day somewhere else, so the last day here is the day before.
        return "\(firstDay) – \(calendar.dayText(calendar.dayBefore(validTo)))"
    }
}

#if DEBUG
#Preview("Homes", traits: .sampleData) {
    NavigationStack { HomeAddressView() }
}
#endif
