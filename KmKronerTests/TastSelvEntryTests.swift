//
//  TastSelvEntryTests.swift
//  KmKronerTests
//

import Foundation
import Testing
@testable import KmKroner

struct TastSelvEntryTests {
    let aarhus = UUID()
    let odense = UUID()
    let esmark = UUID()

    @Test func aNewKmStartsANewEntry() {
        let entries = TastSelvEntry.entries(for: [
            record("2026-08-03", km: 50),
            record("2026-01-05"),
            record("2026-07-31"),
        ], year: 2026)

        #expect(entries.map(\.route.kmPerDay) == [42.6, 50])
        #expect(entries.map(\.firstDay) == ["2026-01-05", "2026-08-03"])
        #expect(entries.map(\.lastDay) == ["2026-07-31", "2026-08-03"])
    }

    @Test func aNewHomeStartsANewEntryEvenWithTheSameKm() {
        let entries = TastSelvEntry.entries(for: [
            record("2026-07-31", home: aarhus),
            record("2026-08-01", home: odense),
        ], year: 2026)

        #expect(entries.map(\.route.homeID) == [aarhus, odense])
    }

    @Test func countsTheDaysInEachMonth() {
        let entries = TastSelvEntry.entries(for: [
            record("2026-01-05"), record("2026-01-31"), record("2026-02-01"), record("2026-12-31"),
        ], year: 2026)

        #expect(entries.map(\.daysPerMonth) == [[1: 2, 2: 1, 12: 1]])
        #expect(entries.map(\.dayCount) == [4])
    }

    @Test func leavesOutEmployerPaidDaysAndOtherYears() {
        let entries = TastSelvEntry.entries(for: [
            record("2025-12-31"),
            record("2026-03-02"),
            record("2026-03-03", reimbursed: true),
            record("2027-01-01"),
        ], year: 2026)

        #expect(entries.map(\.dayKeys) == [["2026-03-02"]])
    }

    @Test func keepsDaysWithoutAKnownHome() {
        let entries = TastSelvEntry.entries(for: [
            record("2026-01-05", home: nil),
            record("2026-02-02", home: aarhus),
        ], year: 2026)

        #expect(entries.map(\.route.homeID) == [nil, aarhus])
        #expect(entries.map(\.dayCount) == [1, 1])
    }

    /// A day at Esmark. Without `home`, the user lives in Aarhus.
    private func record(_ dayKey: String, km: Double = 42.6, reimbursed: Bool = false) -> TripRecord {
        record(dayKey, home: aarhus, km: km, reimbursed: reimbursed)
    }

    private func record(_ dayKey: String, home: UUID?, km: Double = 42.6, reimbursed: Bool = false) -> TripRecord {
        let route = TastSelvRoute(
            homeID: home,
            homeAddress: "",
            workplaceID: esmark,
            workplaceName: "Esmark",
            workplaceAddress: "",
            kmPerDay: km
        )
        return TripRecord(dayKey: dayKey, route: route, reimbursed: reimbursed)
    }
}
