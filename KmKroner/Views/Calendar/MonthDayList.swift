//
//  MonthDayList.swift
//  KmKroner
//

import SwiftUI

/// The days driven in a month, each with its workplaces and km.
struct MonthDayList: View {
    /// By day key, e.g. "2026-11-09".
    let tripsByDay: [String: [Trip]]
    let onOpenDay: (Date) -> Void

    /// Grows with the text size, so the workplaces line up below each other.
    @ScaledMetric private var dayNameWidth = 64

    var body: some View {
        let dayKeys = tripsByDay.keys.sorted()
        VStack(alignment: .leading, spacing: 0) {
            Text(title(dayCount: dayKeys.count))
                .font(.headline)
            ForEach(dayKeys, id: \.self) { dayKey in
                dayRow(tripsByDay[dayKey] ?? [])
            }
        }
    }

    private func dayRow(_ trips: [Trip]) -> some View {
        Button {
            if let date = trips.first?.date { onOpenDay(date) }
        } label: {
            HStack(alignment: .firstTextBaseline) {
                Text(dayName(trips))
                    .foregroundStyle(.secondary)
                    .frame(width: dayNameWidth, alignment: .leading)
                VStack(spacing: 4) {
                    ForEach(trips) { trip in row(for: trip) }
                }
            }
            .frame(minHeight: 44)
            .contentShape(.rect)
        }
        .buttonStyle(.plain)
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
