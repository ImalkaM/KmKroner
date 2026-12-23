//
//  BackfillViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// The backfill form's values, and how many days they would add.
@Observable
final class BackfillViewModel {
    var workplace: Workplace?
    var startDate: Date
    var endDate: Date
    var weekdays = Weekday.workdays

    private let store: TripStore
    private let homes: HomeStore
    private let calendar = DayCalendar.copenhagen

    /// Starts with 1 January to yesterday. On 1 January that's all of last year.
    init(store: TripStore, homes: HomeStore, workplace: Workplace? = nil, now: Date = .now) {
        self.store = store
        self.homes = homes
        self.workplace = workplace
        let yesterday = calendar.dayBefore(now)
        let year = calendar.incomeYear(of: yesterday)
        startDate = calendar.date(fromDayKey: "\(year)-01-01")!
        endDate = yesterday
    }

    /// The chosen weekdays from the start to the end date.
    var dates: [Date] {
        let start = calendar.startOfDay(startDate)
        let end = calendar.startOfDay(endDate)
        // A range that ends before it starts would crash.
        guard start <= end else { return [] }
        return calendar.days(in: start...end, weekdays: weekdays)
    }

    /// `nil` until a workplace is picked.
    var preview: TripStore.BulkResult? {
        guard let workplace else { return nil }
        return try? store.previewBulkInsert(workplace: workplace, dates: dates)
    }

    /// The day the user moved to the current home, if they lived somewhere else
    /// on the start date. Days before it probably need a different km.
    var movedHomeOn: Date? {
        guard let current = try? homes.current(),
              let homeAtStart = try? homes.address(on: startDate),
              homeAtStart.validFrom < current.validFrom
        else { return nil }
        return current.validFrom
    }
}
