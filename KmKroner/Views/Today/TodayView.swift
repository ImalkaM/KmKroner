//
//  TodayView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// One tap logs today's drive to a workplace.
struct TodayView: View {
    @Query(sort: \Workplace.name) private var workplaces: [Workplace]
    @Environment(TripStore.self) private var trips
    @State private var isShowingError = false
    @State private var errorMessage = ""

    private var active: [Workplace] { workplaces.filter { !$0.isArchived } }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    ForEach(active) { workplace in
                        LogButton(workplace: workplace, isLogged: isLogged(workplace)) {
                            log(workplace)
                        }
                    }
                }
                .padding()
            }
            .overlay {
                if active.isEmpty {
                    ContentUnavailableView(
                        "No workplaces yet",
                        systemImage: "building.2",
                        description: Text("Add the places you drive to in Settings.")
                    )
                }
            }
            .navigationTitle("Today")
            .alert("Couldn’t log the trip", isPresented: $isShowingError) {
                Button("OK") {}
            } message: {
                Text(errorMessage)
            }
        }
    }

    private func isLogged(_ workplace: Workplace) -> Bool {
        let today = DayCalendar.copenhagen.dayKey(.now)
        return (workplace.trips ?? []).contains { $0.dayKey == today }
    }

    private func log(_ workplace: Workplace) {
        do {
            // Does nothing if today is already logged.
            try trips.logTrip(workplace: workplace, on: .now)
        } catch {
            errorMessage = error.localizedDescription
            isShowingError = true
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    TodayView()
}
#endif
