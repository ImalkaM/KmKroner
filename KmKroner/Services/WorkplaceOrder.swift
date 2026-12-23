//
//  WorkplaceOrder.swift
//  KmKroner
//

import Foundation

/// The order of the workplaces on Today.
enum WorkplaceOrder {
    /// Most days logged in the 30 days before `today` first, then by name.
    /// Today doesn't count, so the buttons don't move when one is tapped.
    static func mostUsedFirst(_ workplaces: [Workplace], today: Date) -> [Workplace] {
        let calendar = DayCalendar.copenhagen
        let firstDay = calendar.dayKey(calendar.day(-30, from: today))
        let todayKey = calendar.dayKey(today)

        var dayCounts: [UUID: Int] = [:]
        for workplace in workplaces {
            // Day keys like "2026-11-09" sort in date order.
            let recent = (workplace.trips ?? []).filter { $0.dayKey >= firstDay && $0.dayKey < todayKey }
            dayCounts[workplace.id] = recent.count
        }
        return workplaces.sorted { first, second in
            let firstCount = dayCounts[first.id] ?? 0
            let secondCount = dayCounts[second.id] ?? 0
            if firstCount != secondCount { return firstCount > secondCount }
            return first.name.localizedStandardCompare(second.name) == .orderedAscending
        }
    }
}
