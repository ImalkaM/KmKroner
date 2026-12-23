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
    /// The trip the Undo message is about.
    @State private var justLogged: Trip?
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
            .overlay(alignment: .bottom) {
                if let justLogged {
                    UndoMessage(workplaceName: justLogged.workplace?.name ?? "", onUndo: undo)
                }
            }
            .animation(.default, value: justLogged)
            .sensoryFeedback(.success, trigger: justLogged) { _, new in new != nil }
            // Starts over for each new trip.
            .task(id: justLogged) {
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled { justLogged = nil }
            }
            .navigationTitle("Today")
            .alert("Couldn’t save the change", isPresented: $isShowingError) {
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
        save {
            // Does nothing if today is already logged.
            if case .created(let trip) = try trips.logTrip(workplace: workplace, on: .now) {
                justLogged = trip
            }
        }
    }

    private func undo() {
        justLogged = nil
        save { try trips.undoLastLog() }
    }

    private func save(_ change: () throws -> Void) {
        do {
            try change()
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
