//
//  TodayViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// Which day the Today tab shows, and what's logged on it.
@Observable
final class TodayViewModel {
    /// The start of the current Danish day.
    private(set) var today: Date

    private let calendar = DayCalendar.copenhagen

    init() {
        today = calendar.startOfDay(.now)
    }

    /// Moves on to a new day, so it starts unlogged.
    func refreshToday() {
        today = calendar.startOfDay(.now)
    }

    /// The workplaces to show, most used first.
    func active(_ workplaces: [Workplace]) -> [Workplace] {
        let active = workplaces.filter { !$0.isArchived }
        return WorkplaceOrder.mostUsedFirst(active, today: today)
    }

    func todaysTrip(for workplace: Workplace) -> Trip? {
        let todayKey = calendar.dayKey(today)
        return (workplace.trips ?? []).first { $0.dayKey == todayKey }
    }
}
