//
//  CalendarView.swift
//  KmKroner
//

import SwiftUI

/// The month calendar of worked days.
struct CalendarView: View {
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(DayCalendar.copenhagen.monthText(.now))
                        .font(.title2.bold())
                    MonthGrid(month: .now, today: .now)
                }
                .padding()
            }
            .navigationTitle("Calendar")
        }
    }
}

#Preview {
    CalendarView()
}
