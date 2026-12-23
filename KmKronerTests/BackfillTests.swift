//
//  BackfillTests.swift
//  KmKronerTests
//

import Foundation
import SwiftData
import Testing
@testable import KmKroner

@MainActor
struct BackfillTests {
    let container: ModelContainer
    let stores: AppStores
    let calendar = DayCalendar.copenhagen

    init() throws {
        container = try ModelSchema.inMemoryContainer()
        stores = AppStores(container: container)
    }

    @Test(arguments: [
        ["2026-12-23", "2026-01-01", "2026-12-22"],
        ["2027-01-01", "2026-01-01", "2026-12-31"],
        ["2027-01-02", "2027-01-01", "2027-01-01"],
    ])
    func startsWithTheYearUpToYesterday(days: [String]) throws {
        let today = try #require(calendar.date(fromDayKey: days[0]))

        let model = BackfillViewModel(store: stores.trips, homes: stores.homes, now: today)

        #expect(calendar.dayKey(model.startDate) == days[1])
        #expect(calendar.dayKey(model.endDate) == days[2])
    }

    @Test func countsNewAndAlreadyLoggedDays() throws {
        let esmark = Workplace(name: "Esmark", roundTripKm: 42.6)
        try stores.workplaces.add(esmark)
        let monday = try #require(calendar.date(fromDayKey: "2026-11-09"))
        let sunday = try #require(calendar.date(fromDayKey: "2026-11-15"))
        try stores.trips.logTrip(workplace: esmark, on: monday)

        let model = BackfillViewModel(store: stores.trips, homes: stores.homes, workplace: esmark)
        model.startDate = monday
        model.endDate = sunday
        #expect(model.preview == TripStore.BulkResult(inserted: 4, skipped: 1))

        model.weekdays = [.monday, .saturday]
        #expect(model.preview == TripStore.BulkResult(inserted: 1, skipped: 1))

        model.endDate = calendar.dayBefore(monday)
        #expect(model.preview == TripStore.BulkResult(inserted: 0, skipped: 0))
    }

    @Test func warnsOnlyWhenTheStartIsBeforeTheMove() throws {
        let january = try #require(calendar.date(fromDayKey: "2026-01-01"))
        let moveDay = try #require(calendar.date(fromDayKey: "2026-06-01"))
        let model = BackfillViewModel(store: stores.trips, homes: stores.homes)
        let aarhus = HomeAddress(label: "Home", formattedAddress: "Aarhus", latitude: 0, longitude: 0, validFrom: january)
        try stores.homes.moveHome(to: aarhus, from: january)
        model.startDate = january
        #expect(model.movedHomeOn == nil)

        let odense = HomeAddress(label: "Home", formattedAddress: "Odense", latitude: 0, longitude: 0, validFrom: moveDay)
        try stores.homes.moveHome(to: odense, from: moveDay)
        #expect(model.movedHomeOn == moveDay)
        model.startDate = calendar.dayBefore(moveDay)
        #expect(model.movedHomeOn == moveDay)
        model.startDate = moveDay
        #expect(model.movedHomeOn == nil)
    }
}
