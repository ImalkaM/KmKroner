//
//  TodayViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// What the Today tab shows, and what its buttons do.
@Observable
final class TodayViewModel {
    /// The start of the current Danish day.
    private(set) var today: Date
    /// The trip the Undo message is about.
    private(set) var justLogged: Trip?
    /// Set while asking why there were extra trips.
    var extraTrips: ExtraTrips?
    var errorMessage: String?

    private let store: TripStore
    private let calendar = DayCalendar.copenhagen

    init(store: TripStore) {
        self.store = store
        today = calendar.startOfDay(.now)
    }

    /// Moves on to a new day, so it starts unlogged.
    func refreshToday() {
        today = calendar.startOfDay(.now)
    }

    /// The workplaces to show, most used first.
    func active(_ workplaces: [Workplace]) -> [Workplace] {
        let active = workplaces.filter { !$0.isArchived }
        return WorkplaceOrder.mostUsedFirst(active, today: today)
    }

    func todaysTrip(for workplace: Workplace) -> Trip? {
        let todayKey = calendar.dayKey(today)
        return (workplace.trips ?? []).first { $0.dayKey == todayKey }
    }

    /// Also at archived workplaces, since those trips count too.
    func todaysTrips(at workplaces: [Workplace]) -> [Trip] {
        workplaces.compactMap { todaysTrip(for: $0) }
    }

    func log(_ workplace: Workplace) {
        save {
            // Does nothing if today is already logged.
            if case .created(let trip) = try store.logTrip(workplace: workplace, on: .now) {
                justLogged = trip
            }
        }
    }

    func undo() {
        justLogged = nil
        save { try store.undoLastLog() }
    }

    func hideUndo() {
        justLogged = nil
    }

    func remove(_ trip: Trip) {
        // The Undo message may be about this trip.
        justLogged = nil
        save { try store.delete(trip) }
    }

    /// More than one round trip needs a reason first.
    func setTripCount(_ count: Int, for trip: Trip) {
        if count > 1 {
            extraTrips = ExtraTrips(trip: trip, count: count)
        } else {
            save { try store.setTripCount(count, note: trip.note ?? "", for: trip) }
        }
    }

    func setReimbursed(_ reimbursed: Bool, for trip: Trip) {
        trip.reimbursed = reimbursed
        save { try store.save() }
    }

    func asksWentHome(for trips: [Trip]) -> Bool {
        store.asksWentHome(for: trips)
    }

    func wentHomeBetween(_ trips: [Trip]) -> Bool? {
        store.wentHomeBetween(trips)
    }

    func setWentHomeBetween(_ answer: Bool, for trips: [Trip]) {
        save { try store.setWentHomeBetween(answer, for: trips) }
    }

    private func save(_ change: () throws -> Void) {
        do {
            try change()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
