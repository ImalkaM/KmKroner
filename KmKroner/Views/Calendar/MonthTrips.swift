//
//  MonthTrips.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Loads one month's trips and shows them as dots and as a list.
struct MonthTrips: View {
    let month: Date
    let today: Date
    @Query private var trips: [Trip]

    // A query's dates are fixed when it's made, so each month gets a new one.
    init(month: Date, today: Date) {
        self.month = month
        self.today = today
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
            MonthGrid(month: month, today: today, tripsByDay: tripsByDay)
            MonthDayList(tripsByDay: tripsByDay)
        }
    }
}
