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
            Text("\(calendar.dayNumber(day))")
                .fontWeight(isToday ? .bold : .regular)
                .foregroundStyle(calendar.isFuture(day, now: today) ? .tertiary : .primary)
                .frame(maxWidth: .infinity, minHeight: 44)
                .overlay {
                    if isToday { Circle().stroke(.tint, lineWidth: 2) }
                }
                .accessibilityLabel(calendar.dayText(day))
        } else {
            Color.clear
                .frame(height: 44)
        }
    }
}

#Preview {
    let calendar = DayCalendar.copenhagen
    MonthGrid(
        month: calendar.date(fromDayKey: "2026-11-01")!,
        today: calendar.date(fromDayKey: "2026-11-09")!
    )
    .padding()
}
