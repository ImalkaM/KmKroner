//
//  TodayHeader.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// Today's date, and how many days are logged this year.
struct TodayHeader: View {
    private let today: Date
    private let year: Int
    @Query private var trips: [Trip]

    init(today: Date) {
        let calendar = DayCalendar.copenhagen
        self.today = today
        year = calendar.incomeYear(of: today)
        let start = calendar.date(fromDayKey: "\(year)-01-01")!
        let end = calendar.date(fromDayKey: "\(year + 1)-01-01")!
        _trips = Query(filter: #Predicate { $0.date >= start && $0.date < end })
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(DayCalendar.copenhagen.fullDayText(today))
                .font(.headline)
            Text(daysLogged)
                .font(.subheadline)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var daysLogged: LocalizedStringKey {
        // A day with trips to two workplaces is still one day.
        let count = Set(trips.map(\.dayKey)).count
        // As text, because a number would be shown as "2.026".
        let year = String(year)
        return switch count {
        case 0: "No days logged in \(year)"
        case 1: "1 day logged in \(year)"
        default: "\(count) days logged in \(year)"
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    TodayHeader(today: .now)
        .padding()
}
#endif
