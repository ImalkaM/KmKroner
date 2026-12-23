//
//  WorkplaceFormTests.swift
//  KmKronerTests
//

import Contacts
import CoreLocation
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

        let form = WorkplaceFormViewModel(store: stores.workplaces, homes: stores.homes, workplace: esmark)
        form.roundTripKm = 50
        #expect(form.save())

        // The same workplace is updated, not added a second time.
        let workplaces = try container.mainContext.fetch(FetchDescriptor<Workplace>())
        #expect(workplaces.map(\.roundTripKm) == [50])
        #expect(esmark.trips?.map(\.roundTripKm) == [40])
    }

    /// The old km belongs to the old address, so it would be wrong for the new one.
    @Test func aFailedMeasurementLeavesNoKmFromTheOldAddress() async throws {
        let container = try ModelSchema.inMemoryContainer()
        let stores = AppStores(container: container)
        let home = HomeAddress(label: "Home", formattedAddress: "", latitude: 56.15, longitude: 10.20, validFrom: .now)
        try stores.homes.moveHome(to: home, from: .now)
        var isOffline = false
        let provider = MockRouteProvider { _, _ in
            if isOffline { throw URLError(.notConnectedToInternet) }
            return 23_400
        }
        let form = WorkplaceFormViewModel(
            store: stores.workplaces, homes: stores.homes, routes: RouteDistanceService(provider: provider)
        )
        form.name = "Esmark"
        let address = PickedAddress(
            postalAddress: CNPostalAddress(), coordinate: CLLocationCoordinate2D(latitude: 56.04, longitude: 9.93)
        )

        await form.pickAddress(address)
        #expect(form.roundTripKm == 47)
        #expect(form.distanceSource == .route)

        isOffline = true
        await form.pickAddress(address)
        #expect(form.roundTripKm == nil)
        #expect(!form.canSave)

        // A number the user typed is theirs, so a new address leaves it alone.
        form.roundTripKm = 50
        isOffline = false
        await form.pickAddress(address)
        #expect(form.roundTripKm == 50)
    }
}
