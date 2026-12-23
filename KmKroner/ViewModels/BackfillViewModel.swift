//
//  BackfillViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// What one backfill added.
struct Backfill {
    let batchID: UUID
    let dayCount: Int
    let startDate: Date
}

/// The backfill form's values, and how many days they would add.
@Observable
final class BackfillViewModel {
    var workplace: Workplace?
    var startDate: Date
    var endDate: Date
    var weekdays = Weekday.workdays
    /// Why adding failed, in words the form can show.
    var errorMessage: String?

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

    var canAdd: Bool { (preview?.inserted ?? 0) > 0 }

    /// Logs the new days. Returns what was added, or `nil` if nothing was.
    func add() -> Backfill? {
        guard let workplace, canAdd else { return nil }
        let batchID = UUID()
        do {
            let result = try store.bulkInsert(workplace: workplace, dates: dates, batchID: batchID)
            return Backfill(batchID: batchID, dayCount: result.inserted, startDate: startDate)
        } catch {
            errorMessage = error.localizedDescription
            return nil
        }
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
