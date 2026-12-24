//
//  SummaryViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// The numbers the Summary tab shows for one income year.
@Observable
final class SummaryViewModel {
    private(set) var year = DayCalendar.copenhagen.incomeYear(of: .now)

    /// A day with trips to two workplaces is still one day.
    func dayCount(_ trips: [Trip]) -> Int {
        let dayKeys = trips.map(\.dayKey).filter { $0.hasPrefix("\(year)-") }
        return Set(dayKeys).count
    }

    func entries(_ trips: [Trip], homes: [HomeAddress]) -> [TastSelvEntry] {
        let records = trips.map { $0.tripRecord(homes: homes) }
        return TastSelvEntry.entries(for: records, year: year)
    }
}
