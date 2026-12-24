//
//  SummaryViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// The numbers the Summary tab shows for one income year.
@Observable
final class SummaryViewModel {
    /// The year chosen in the picker.
    var year = DayCalendar.copenhagen.incomeYear(of: .now)

    /// The years with trips, plus the current one, newest first.
    func years(_ trips: [Trip]) -> [Int] {
        let calendar = DayCalendar.copenhagen
        var years = Set(trips.map { calendar.incomeYear(of: $0.date) })
        years.insert(calendar.incomeYear(of: .now))
        return years.sorted(by: >)
    }

    /// Goes back to the newest year if the last trip of the chosen one was deleted.
    func leaveMissingYear(years: [Int]) {
        if !years.contains(year) { year = years[0] }
    }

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
