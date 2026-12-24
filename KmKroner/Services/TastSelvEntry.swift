//
//  TastSelvEntry.swift
//  KmKroner
//

import Foundation

/// What must be the same for days to share one TastSelv entry.
nonisolated struct TastSelvRoute: Hashable, Sendable {
    /// `nil` when no home is known for that day.
    let homeID: UUID?
    let homeAddress: String
    let workplaceID: UUID?
    let workplaceName: String
    let workplaceAddress: String
    /// All round trips that day, so two trips of 18 km are 36.
    let kmPerDay: Double
}

/// One day's driving to one workplace.
nonisolated struct TripRecord: Sendable {
    /// The day as "2026-11-09".
    let dayKey: String
    let route: TastSelvRoute
    /// Round trips that day.
    let tripCount: Int
    let reimbursed: Bool
    let bridge: Bridge?

    /// Days the employer pays for don't count, because they give no deduction.
    func counts(in year: Int) -> Bool {
        !reimbursed && dayKey.hasPrefix("\(year)-")
    }
}

/// One deduction to type into TastSelv: the period, days per month and km per day.
nonisolated struct TastSelvEntry: Identifiable, Sendable {
    let route: TastSelvRoute
    /// Every day driven, oldest first. Never empty.
    let dayKeys: [String]
    /// Days driven over each toll bridge. TastSelv asks for days, not crossings.
    let bridgeDays: [Bridge: Int]

    var id: TastSelvRoute { route }
    var firstDay: String { dayKeys[0] }
    var lastDay: String { dayKeys[dayKeys.count - 1] }
    var dayCount: Int { dayKeys.count }

    /// Days driven by month number, 1–12. Months without driving are left out.
    var daysPerMonth: [Int: Int] {
        var days: [Int: Int] = [:]
        for dayKey in dayKeys {
            // "2026-11-09" → 11
            let month = Int(dayKey.dropFirst(5).prefix(2)) ?? 0
            days[month, default: 0] += 1
        }
        return days
    }

    /// The entries for one income year, by workplace name and then first day.
    /// Expects one record per workplace per day, which `TripStore` ensures.
    static func entries(for records: [TripRecord], year: Int) -> [TastSelvEntry] {
        let counted = records.filter { $0.counts(in: year) }
        let groups = Dictionary(grouping: counted, by: \.route)
        let entries = groups.map { route, records in
            var bridgeDays: [Bridge: Int] = [:]
            for record in records {
                if let bridge = record.bridge {
                    bridgeDays[bridge, default: 0] += 1
                }
            }
            return TastSelvEntry(
                route: route,
                dayKeys: records.map(\.dayKey).sorted(),
                bridgeDays: bridgeDays
            )
        }
        return entries.sorted { first, second in
            if first.route.workplaceName != second.route.workplaceName {
                return first.route.workplaceName < second.route.workplaceName
            }
            if first.firstDay != second.firstDay {
                return first.firstDay < second.firstDay
            }
            return first.route.kmPerDay < second.route.kmPerDay
        }
    }
}
