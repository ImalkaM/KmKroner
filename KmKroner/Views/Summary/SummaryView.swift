//
//  SummaryView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// The year's driving, as the numbers TastSelv asks for.
struct SummaryView: View {
    @State private var model = SummaryViewModel()
    @Query private var trips: [Trip]
    @Query private var homes: [HomeAddress]

    var body: some View {
        let years = model.years(trips)
        let dayCount = model.dayCount(trips)
        let entries = model.entries(trips, homes: homes)
        NavigationStack {
            List {
                if dayCount > 0 {
                    SummaryHeadline(dayCount: dayCount, entryCount: entries.count)
                }
                ForEach(entries) { entry in
                    EntryCard(entry: entry)
                }
            }
            .overlay {
                if dayCount == 0 {
                    ContentUnavailableView(
                        "No days logged in \(String(model.year))",
                        systemImage: "car",
                        description: Text("Log the days you drive to work, and the numbers for TastSelv show up here.")
                    )
                }
            }
            .toolbar {
                Picker("Year", selection: $model.year) {
                    ForEach(years, id: \.self) { year in
                        // As text, because a number would be shown as "2.026".
                        Text(String(year))
                    }
                }
            }
            .onChange(of: years) { model.leaveMissingYear(years: years) }
            .navigationTitle("Summary")
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    SummaryView()
}
#endif
