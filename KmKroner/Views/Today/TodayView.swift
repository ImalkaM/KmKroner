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
    @Environment(WorkplaceStore.self) private var store
    @Environment(HomeStore.self) private var homes
    @Environment(\.scenePhase) private var scenePhase
    @State private var today = DayCalendar.copenhagen.dayKey(.now)
    @State private var isAdding = false
    /// Set while asking why there were extra trips.
    @State private var extraTrips: ExtraTrips?
    /// The trip the Undo message is about.
    @State private var justLogged: Trip?
    @State private var errorMessage: String?

    private var active: [Workplace] {
        let active = workplaces.filter { !$0.isArchived }
        guard let day = DayCalendar.copenhagen.date(fromDayKey: today) else { return active }
        return WorkplaceOrder.mostUsedFirst(active, today: day)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack {
                    if let day = DayCalendar.copenhagen.date(fromDayKey: today) {
                        TodayHeader(today: day)
                            .padding(.bottom, 8)
                    }
                    ForEach(active) { workplace in
                        let trip = todaysTrip(for: workplace)
                        LogButton(
                            workplace: workplace,
                            trip: trip,
                            onLog: { log(workplace) },
                            onSetTripCount: { count in
                                if let trip { setTripCount(count, for: trip) }
                            },
                            onSetReimbursed: { reimbursed in
                                if let trip {
                                    trip.reimbursed = reimbursed
                                    save { try trips.save() }
                                }
                            },
                            onRemove: { if let trip { remove(trip) } }
                        )
                    }
                }
                // Without this, an empty list has no width and squeezes the overlay.
                .frame(maxWidth: .infinity)
                .padding()
            }
            .overlay {
                if active.isEmpty {
                    ContentUnavailableView {
                        Label("Where do you drive to?", systemImage: "building.2")
                    } description: {
                        Text("Add a workplace, then log each day with one tap.")
                    } actions: {
                        Button("Add workplace") { isAdding = true }
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                // Without a context, the trip was removed in the calendar.
                if let justLogged, justLogged.modelContext != nil {
                    UndoMessage(text: "Logged \(justLogged.workplace?.name ?? "")", onUndo: undo)
                }
            }
            .animation(.default, value: justLogged)
            .sensoryFeedback(.success, trigger: justLogged) { _, new in new != nil }
            // Starts over for each new trip.
            .task(id: justLogged) {
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled { justLogged = nil }
            }
            // Runs again when the app is reopened, so a new day starts unlogged.
            .task(id: scenePhase) {
                while !Task.isCancelled {
                    today = DayCalendar.copenhagen.dayKey(.now)
                    try? await Task.sleep(for: .seconds(60))
                }
            }
            .sheet(isPresented: $isAdding) {
                WorkplaceFormView(model: WorkplaceFormViewModel(store: store, homes: homes))
            }
            .sheet(item: $extraTrips) { ExtraTripsView(extraTrips: $0) }
            .navigationTitle("Today")
            .saveErrorAlert($errorMessage)
        }
    }

    private func todaysTrip(for workplace: Workplace) -> Trip? {
        (workplace.trips ?? []).first { $0.dayKey == today }
    }

    private func log(_ workplace: Workplace) {
        save {
            // Does nothing if today is already logged.
            if case .created(let trip) = try trips.logTrip(workplace: workplace, on: .now) {
                justLogged = trip
            }
        }
    }

    private func setTripCount(_ count: Int, for trip: Trip) {
        if count > 1 {
            extraTrips = ExtraTrips(trip: trip, count: count)
        } else {
            save { try trips.setTripCount(count, note: trip.note ?? "", for: trip) }
        }
    }

    private func undo() {
        justLogged = nil
        save { try trips.undoLastLog() }
    }

    private func remove(_ trip: Trip) {
        // The Undo message may be about this trip.
        justLogged = nil
        save { try trips.delete(trip) }
    }

    private func save(_ change: () throws -> Void) {
        do {
            try change()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    TodayView()
}
#endif
