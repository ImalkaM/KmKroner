//
//  TastSelvEntry.swift
//  KmKroner
//

import Foundation

/// A work address in TastSelv.
nonisolated struct TastSelvWorkplace: Hashable, Sendable {
    let id: UUID?
    let name: String
    let address: String
}

/// What must be the same for days to share one TastSelv entry.
nonisolated struct TastSelvRoute: Hashable, Sendable {
    /// `nil` when no home is known for that day.
    let homeID: UUID?
    let homeAddress: String
    /// More than one when the user drove straight from job to job.
    let workplaces: [TastSelvWorkplace]
    /// All round trips that day, so two trips of 18 km are 36.
    /// `nil` for triangular driving, where TastSelv fills in the km.
    let kmPerDay: Double?

    /// "Esmark", or "Esmark + Norlax".
    var title: String { workplaces.map(\.name).joined(separator: " + ") }
}

/// One day's driving to one workplace, or to several on a triangular day.
nonisolated struct TripRecord: Sendable {
    /// The day as "2026-11-09".
    let dayKey: String
    let route: TastSelvRoute
    /// Round trips that day.
    let tripCount: Int
    /// `nil` until the user has answered.
    let wentHomeBetween: Bool?
    let reimbursed: Bool
    let bridges: Set<Bridge>

    /// Days the employer pays for don't count, because they give no deduction.
    func counts(in year: Int) -> Bool {
        !reimbursed && dayKey.hasPrefix("\(year)-")
    }

    /// Turns the records of each triangular day into one, so the day isn't
    /// counted once per workplace.
    static func joiningTriangularDays(_ records: [TripRecord]) -> [TripRecord] {
        var result: [TripRecord] = []
        for day in Dictionary(grouping: records, by: \.dayKey).values {
            let isTriangular = day.count > 1
                && day.allSatisfy { $0.wentHomeBetween == false && $0.tripCount == 1 }
            if isTriangular {
                result.append(joined(day))
            } else {
                result += day
            }
        }
        return result
    }

    private static func joined(_ day: [TripRecord]) -> TripRecord {
        let route = TastSelvRoute(
            homeID: day[0].route.homeID,
            homeAddress: day[0].route.homeAddress,
            // Sorted, so the same workplaces always give the same route.
            workplaces: day.flatMap(\.route.workplaces).sorted { $0.name < $1.name },
            kmPerDay: nil
        )
        return TripRecord(
            dayKey: day[0].dayKey,
            route: route,
            tripCount: 1,
            wentHomeBetween: false,
            reimbursed: false,
            bridges: Set(day.flatMap(\.bridges))
        )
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
        let groups = Dictionary(grouping: TripRecord.joiningTriangularDays(counted), by: \.route)
        let entries = groups.map { route, records in
            var bridgeDays: [Bridge: Int] = [:]
            for record in records {
                for bridge in record.bridges {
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
            if first.route.title != second.route.title {
                return first.route.title < second.route.title
            }
            if first.firstDay != second.firstDay {
                return first.firstDay < second.firstDay
            }
            return (first.route.kmPerDay ?? 0) < (second.route.kmPerDay ?? 0)
        }
    }
}
