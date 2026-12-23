//
//  MonthTrips.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Loads one month's trips and shows them as dots, totals and a list.
struct MonthTrips: View {
    let month: Date
    let today: Date
    let onOpenDay: (Date) -> Void
    @Query private var trips: [Trip]

    // A query's dates are fixed when it's made, so each month gets a new one.
    init(month: Date, today: Date, onOpenDay: @escaping (Date) -> Void) {
        self.month = month
        self.today = today
        self.onOpenDay = onOpenDay
        let interval = DayCalendar.copenhagen.monthInterval(of: month)
        let start = interval.start, end = interval.end
        _trips = Query(
            filter: #Predicate { $0.date >= start && $0.date < end },
            sort: [SortDescriptor(\.date), SortDescriptor(\.createdAt)]
        )
    }

    var body: some View {
        let tripsByDay = Dictionary(grouping: trips, by: \.dayKey)
        VStack(alignment: .leading, spacing: 24) {
            MonthGrid(month: month, today: today, tripsByDay: tripsByDay, onOpenDay: onOpenDay)
            VStack(alignment: .leading, spacing: 16) {
                Text(title(dayCount: tripsByDay.count))
                    .font(.headline)
                if !trips.isEmpty {
                    MonthTotals(totals: WorkplaceTotal.totals(for: trips.map(\.workplaceDay)))
                    DisclosureGroup("Show all days") {
                        MonthDayList(tripsByDay: tripsByDay, onOpenDay: onOpenDay)
                    }
                }
            }
        }
    }

    private func title(dayCount: Int) -> LocalizedStringKey {
        switch dayCount {
        case 0: "No days driven"
        case 1: "1 day driven"
        default: "\(dayCount) days driven"
        }
    }
}
