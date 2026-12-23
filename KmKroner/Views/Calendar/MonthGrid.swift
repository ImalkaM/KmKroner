//
//  MonthGrid.swift
//  KmKroner
//

import SwiftUI

/// One month: a row per week, with the week number first.
struct MonthGrid: View {
    /// Any day in the month to show.
    let month: Date
    let today: Date
    /// By day key, e.g. "2026-11-09".
    let tripsByDay: [String: [Trip]]
    let onOpenDay: (Date) -> Void

    private let calendar = DayCalendar.copenhagen

    var body: some View {
        let weeks = calendar.weeks(inMonthOf: month)
        Grid(horizontalSpacing: 0, verticalSpacing: 8) {
            GridRow {
                Text("Wk")
                    .accessibilityHidden(true)
                // The second week is always full, so it has all seven names.
                ForEach(weeks[1].days, id: \.self) { day in
                    if let day {
                        Text(calendar.weekdayText(day))
                            .frame(maxWidth: .infinity)
                    }
                }
            }
            .font(.caption)
            .foregroundStyle(.secondary)

            ForEach(weeks) { week in
                GridRow {
                    Text("\(week.number)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        // Level with the day numbers, which have dots below.
                        .padding(.bottom, 10)
                        .accessibilityLabel("Week \(week.number)")
                    // By position, since empty days are all nil.
                    ForEach(0..<7, id: \.self) { index in
                        dayCell(week.days[index])
                    }
                }
            }
        }
        .lineLimit(1)
        .minimumScaleFactor(0.5)
        // Any larger and the eight columns run into each other.
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }

    @ViewBuilder
    private func dayCell(_ day: Date?) -> some View {
        if let day {
            let isToday = calendar.dayKey(day) == calendar.dayKey(today)
            let trips = tripsByDay[calendar.dayKey(day)] ?? []
            Button { onOpenDay(day) } label: {
                VStack(spacing: 2) {
                    Text("\(calendar.dayNumber(day))")
                        .fontWeight(isToday ? .bold : .regular)
                    dots(for: trips)
                }
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay {
                    if isToday { Circle().stroke(.tint, lineWidth: 2) }
                }
                .contentShape(.rect)
            }
            // Plain, or the numbers turn blue like links.
            .buttonStyle(.plain)
            .disabled(calendar.isFuture(day, now: today))
            .accessibilityLabel(label(for: day, trips: trips))
        } else {
            Color.clear
                .frame(height: 44)
        }
    }

    /// One dot per workplace, at most three, then "+".
    private func dots(for trips: [Trip]) -> some View {
        HStack(spacing: 2) {
            ForEach(trips.prefix(3)) { trip in
                Circle()
                    .fill(WorkplaceColor(tag: trip.workplace?.colorTag).color)
                    .frame(width: 6, height: 6)
            }
            if trips.count > 3 {
                Text("+")
                    .font(.system(size: 10, weight: .bold))
            }
        }
        // The same height with or without dots, so the numbers line up.
        .frame(height: 8)
    }

    /// For VoiceOver: "9 Nov 2026, Esmark, Wolt".
    private func label(for day: Date, trips: [Trip]) -> String {
        let names = trips.compactMap { $0.workplace?.name }
        return ([calendar.dayText(day)] + names).joined(separator: ", ")
    }
}

#Preview {
    let calendar = DayCalendar.copenhagen
    MonthGrid(
        month: calendar.date(fromDayKey: "2026-11-01")!,
        today: calendar.date(fromDayKey: "2026-11-09")!,
        tripsByDay: [:],
        onOpenDay: { _ in }
    )
    .padding()
}
