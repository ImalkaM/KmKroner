//
//  CalendarViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// Which month the Calendar tab shows.
@Observable
final class CalendarViewModel {
    /// Any day in the month on screen.
    private(set) var month = Date.now
    private(set) var today = Date.now

    private let calendar = DayCalendar.copenhagen

    var isCurrentMonth: Bool { calendar.isSameMonth(month, today) }

    func showPreviousMonth() {
        month = calendar.month(-1, from: month)
    }

    /// Stops at the current month, since future days can't be logged.
    func showNextMonth() {
        guard !isCurrentMonth else { return }
        month = calendar.month(1, from: month)
    }

    func showCurrentMonth() {
        month = today
    }

    func showMonth(of day: Date) {
        month = day
    }

    /// Moves on to a new day, and to the new month if the old one was showing.
    func refreshToday() {
        let wasCurrentMonth = isCurrentMonth
        today = .now
        if wasCurrentMonth { month = today }
    }
}
