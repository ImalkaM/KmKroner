//
//  WorkplaceFormTests.swift
//  KmKronerTests
//

import Foundation
import SwiftData
import Testing
@testable import KmKroner

/// Tests for saving the workplace form.
@MainActor
struct WorkplaceFormTests {
    /// Changing logged trips here would give SKAT wrong km for days already driven.
    @Test func editingKeepsTheKmOfLoggedTrips() throws {
        let container = try ModelSchema.inMemoryContainer()
        let stores = AppStores(container: container)
        let esmark = Workplace(name: "Esmark", roundTripKm: 40)
        try stores.workplaces.add(esmark)
        try stores.trips.logTrip(workplace: esmark, on: .now)

        let form = WorkplaceFormViewModel(store: stores.workplaces, workplace: esmark)
        form.roundTripKm = 50
        #expect(form.save())

        // The same workplace is updated, not added a second time.
        let workplaces = try container.mainContext.fetch(FetchDescriptor<Workplace>())
        #expect(workplaces.map(\.roundTripKm) == [50])
        #expect(esmark.trips?.map(\.roundTripKm) == [40])
    }
}
