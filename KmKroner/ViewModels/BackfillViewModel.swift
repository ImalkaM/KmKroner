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
    private let calendar = DayCalendar.copenhagen

    /// Starts with 1 January to yesterday. On 1 January that's all of last year.
    init(store: TripStore, workplace: Workplace? = nil, now: Date = .now) {
        self.store = store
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
}
