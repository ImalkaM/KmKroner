//
//  MonthDayList.swift
//  KmKroner
//

import SwiftUI

/// The days driven in a month, each with its workplaces and km.
struct MonthDayList: View {
    /// By day key, e.g. "2026-11-09".
    let tripsByDay: [String: [Trip]]

    var body: some View {
        let dayKeys = tripsByDay.keys.sorted()
        VStack(alignment: .leading, spacing: 12) {
            Text(title(dayCount: dayKeys.count))
                .font(.headline)
            Grid(alignment: .leading, horizontalSpacing: 16, verticalSpacing: 12) {
                ForEach(dayKeys, id: \.self) { dayKey in
                    let trips = tripsByDay[dayKey] ?? []
                    GridRow(alignment: .firstTextBaseline) {
                        Text(dayName(trips))
                            .foregroundStyle(.secondary)
                        VStack(spacing: 4) {
                            ForEach(trips) { trip in row(for: trip) }
                        }
                    }
                }
            }
        }
    }

    private func row(for trip: Trip) -> some View {
        HStack {
            Circle()
                .fill(WorkplaceColor(tag: trip.workplace?.colorTag).color)
                .frame(width: 8, height: 8)
            Text(trip.workplace?.name ?? "")
            Spacer()
            DistanceText(km: trip.roundTripKm, tripCount: trip.tripCount)
                .foregroundStyle(.secondary)
        }
    }

    private func title(dayCount: Int) -> LocalizedStringKey {
        switch dayCount {
        case 0: "No days driven"
        case 1: "1 day driven"
        default: "\(dayCount) days driven"
        }
    }

    /// "Mon 9". The month is already in the header.
    private func dayName(_ trips: [Trip]) -> String {
        guard let date = trips.first?.date else { return "" }
        let calendar = DayCalendar.copenhagen
        return "\(calendar.weekdayText(date)) \(calendar.dayNumber(date))"
    }
}
