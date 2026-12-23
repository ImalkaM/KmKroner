//
//  WorkplaceTotalsTests.swift
//  KmKronerTests
//

import Foundation
import Testing
@testable import KmKroner

@MainActor
struct WorkplaceTotalsTests {
    let esmark = Workplace(name: "Esmark", roundTripKm: 42.6)
    let wolt = Workplace(name: "Wolt", roundTripKm: 18)

    @Test func countsTheDaysAtEachWorkplace() {
        let trips = [trip(wolt), trip(esmark), trip(esmark)]

        #expect(rows(trips) == ["Esmark 2 × 42.6", "Wolt 1 × 18.0"])
    }

    @Test func keepsADayWithTwoRoundTripsApart() {
        let trips = [trip(wolt, tripCount: 2), trip(wolt), trip(wolt)]

        #expect(rows(trips) == ["Wolt 2 × 18.0", "Wolt 1 × 36.0"])
    }

    @Test func keepsTheOldKmApartAfterAChange() {
        var trips = [trip(esmark), trip(esmark)]
        esmark.roundTripKm = 50
        trips.append(trip(esmark))

        #expect(rows(trips) == ["Esmark 2 × 42.6", "Esmark 1 × 50.0"])
    }

    @Test func keepsEmployerPaidDaysApart() {
        let trips = [trip(esmark, reimbursed: true), trip(esmark), trip(esmark)]

        #expect(rows(trips) == ["Esmark 2 × 42.6", "Esmark 1 × 42.6 paid"])
    }

    // The day itself doesn't matter for the count.
    private func trip(_ workplace: Workplace, tripCount: Int = 1, reimbursed: Bool = false) -> Trip {
        Trip(day: .now, workplace: workplace, tripCount: tripCount, reimbursed: reimbursed)
    }

    /// Each total as text, e.g. "Esmark 2 × 42.6".
    private func rows(_ trips: [Trip]) -> [String] {
        WorkplaceTotal.totals(for: trips.map(\.workplaceDay)).map { total in
            "\(total.day.name) \(total.dayCount) × \(total.day.kmPerDay)" + (total.day.reimbursed ? " paid" : "")
        }
    }
}
