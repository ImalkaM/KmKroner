//
//  SummaryViewModelTests.swift
//  KmKronerTests
//

import Foundation
import Testing
@testable import KmKroner

@MainActor
struct SummaryViewModelTests {
    @Test func offersYearsWithTripsAndTheCurrentYear() throws {
        let calendar = DayCalendar.copenhagen
        let currentYear = calendar.incomeYear(of: .now)
        let workplace = Workplace(name: "Esmark", roundTripKm: 42.6)
        let dayKeys = ["2023-12-31", "2025-01-01", "2025-06-02"]
        let trips = try dayKeys.map { dayKey in
            Trip(day: try #require(calendar.date(fromDayKey: dayKey)), workplace: workplace)
        }

        #expect(SummaryViewModel().years(trips) == [currentYear, 2025, 2023])
    }
}
