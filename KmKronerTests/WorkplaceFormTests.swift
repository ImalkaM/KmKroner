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

@MainActor
struct WorkplaceFormTests {
    @Test func editingKeepsTheKmOfLoggedTrips() throws {
        let container = try ModelSchema.inMemoryContainer()
        let stores = AppStores(container: container)
        let esmark = Workplace(name: "Esmark", roundTripKm: 40)
        try stores.workplaces.add(esmark)
        try stores.trips.logTrip(workplace: esmark, on: .now)

        let form = WorkplaceFormViewModel(store: stores.workplaces, homes: stores.homes, workplace: esmark)
        form.roundTripKm = 50
        #expect(form.save())

        let workplaces = try container.mainContext.fetch(FetchDescriptor<Workplace>())
        #expect(workplaces.map(\.roundTripKm) == [50])
        #expect(esmark.trips?.map(\.roundTripKm) == [40])
    }

    @Test func onlyTripsSinceTheMoveChange() throws {
        let container = try ModelSchema.inMemoryContainer()
        let stores = AppStores(container: container)
        let october = DayCalendar.copenhagen.date(fromDayKey: "2026-10-31")!
        let november = DayCalendar.copenhagen.date(fromDayKey: "2026-11-01")!
        let esmark = Workplace(name: "Esmark", roundTripKm: 40)
        try stores.workplaces.add(esmark)
        try stores.trips.logTrip(workplace: esmark, on: october)
        try stores.trips.logTrip(workplace: esmark, on: november)
        let home = HomeAddress(label: "Home", formattedAddress: "", latitude: 0, longitude: 0, validFrom: november)
        try stores.homes.moveHome(to: home, from: november)

        let form = WorkplaceFormViewModel(store: stores.workplaces, homes: stores.homes, workplace: esmark)
        #expect(!form.canChangeEarlierTrips)
        form.roundTripKm = 50
        #expect(form.canChangeEarlierTrips)
        #expect(form.earlierTripCount == 1)

        form.changesEarlierTrips = true
        #expect(form.save())
        #expect(try stores.trips.trips(on: "2026-10-31").map(\.roundTripKm) == [40])
        #expect(try stores.trips.trips(on: "2026-11-01").map(\.roundTripKm) == [50])
    }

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

        // A typed km is left alone.
        form.roundTripKm = 50
        isOffline = false
        await form.pickAddress(address)
        #expect(form.roundTripKm == 50)
    }
}
