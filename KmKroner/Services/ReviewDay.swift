//
//  ReviewDay.swift
//  KmKroner
//

import Foundation

/// A day the user should check before typing the numbers into TastSelv.
nonisolated struct ReviewDay: Identifiable, Sendable {
    /// The day as "2026-11-09".
    let dayKey: String
    /// Every workplace driven to that day, by name.
    let workplaceNames: [String]
    /// Several workplaces, and not yet answered if the user went home in between.
    let needsAnswer: Bool
    /// More than one round trip to the same workplace.
    let hasExtraRoundTrips: Bool

    var id: String { dayKey }

    /// The days to check in one income year, oldest first.
    static func days(for records: [TripRecord], year: Int) -> [ReviewDay] {
        let counted = records.filter { $0.counts(in: year) }
        let groups = Dictionary(grouping: counted, by: \.dayKey)
        let days = groups.map { dayKey, records in
            ReviewDay(
                dayKey: dayKey,
                workplaceNames: records.map(\.route.title).sorted(),
                needsAnswer: records.count > 1 && records.contains { $0.wentHomeBetween == nil },
                hasExtraRoundTrips: records.contains { $0.tripCount > 1 }
            )
        }
        return days
            .filter { $0.needsAnswer || $0.hasExtraRoundTrips }
            .sorted { $0.dayKey < $1.dayKey }
    }
}
