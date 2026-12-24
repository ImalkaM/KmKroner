//
//  TripRecord.swift
//  KmKroner
//

import Foundation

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
            workplaces: day.flatMap(\.route.workplaces).sorted(by: isBefore),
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

    /// A fixed order, so the same workplaces always give the same route.
    /// Two workplaces can have the same name, and even the same address.
    private static func isBefore(_ first: TastSelvWorkplace, _ second: TastSelvWorkplace) -> Bool {
        if first.name != second.name { return first.name < second.name }
        if first.address != second.address { return first.address < second.address }
        return (first.id?.uuidString ?? "") < (second.id?.uuidString ?? "")
    }
}
