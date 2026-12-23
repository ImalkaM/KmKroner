//
//  WorkplaceTotals.swift
//  KmKroner
//

import Foundation

/// What one trip says about its day. Equal values are counted together.
nonisolated struct WorkplaceDay: Hashable, Sendable {
    let workplaceID: UUID?
    let name: String
    let colorTag: String?
    /// All round trips that day, so two trips of 18 km are 36.
    let kmPerDay: Double
    let reimbursed: Bool
}

/// A number of equal days at one workplace, e.g. "Esmark, 11 days, 42.6 km".
nonisolated struct WorkplaceTotal: Identifiable, Sendable {
    let day: WorkplaceDay
    var dayCount: Int

    var id: WorkplaceDay { day }

    /// Counts the days, by workplace name and then most days first.
    /// Expects one value per workplace per day, which `TripStore` ensures.
    static func totals(for days: [WorkplaceDay]) -> [WorkplaceTotal] {
        var totals: [WorkplaceTotal] = []
        for day in days {
            if let index = totals.firstIndex(where: { $0.day == day }) {
                totals[index].dayCount += 1
            } else {
                totals.append(WorkplaceTotal(day: day, dayCount: 1))
            }
        }
        return totals.sorted { first, second in
            if first.day.name != second.day.name {
                return first.day.name < second.day.name
            }
            return first.dayCount > second.dayCount
        }
    }
}
