//
//  TripStore.swift
//  KmKroner
//

import Foundation
import Observation
import SwiftData

/// The only place trips are inserted, changed in ways with rules, or deleted.
/// Views read trips with `@Query` and write through this store.
// @Observable so it can go in the environment and the Undo toast can read lastLog.
@Observable
final class TripStore {
    /// What `logTrip` did.
    enum LogResult {
        case created(Trip)
        /// The workplace already had a trip that day; it was left unchanged.
        case alreadyLogged(Trip)
    }

    /// What `bulkInsert` did, or would do for `previewBulkInsert`.
    struct BulkResult: Equatable {
        var inserted: Int
        /// Days skipped because that workplace already had a trip.
        var skipped: Int
    }

    enum TripError: LocalizedError {
        case missingNote

        var errorDescription: String? { String(localized: "Write a note about why there were extra trips.") }
    }

    private let context: ModelContext

    /// The last trip logged on Today, for Undo. Cleared by `undoLastLog`.
    private(set) var lastLog: Trip?

    init(context: ModelContext) {
        self.context = context
    }

    // MARK: Logging

    /// Logs one trip to `workplace` on the Copenhagen day of `day`. A second
    /// log for the same day does nothing: TastSelv counts days, not taps.
    @discardableResult
    func logTrip(workplace: Workplace, on day: Date, createdVia: CreatedVia = .today) throws -> LogResult {
        if let existing = try trip(for: workplace, dayKey: DayCalendar.copenhagen.dayKey(day)) {
            return .alreadyLogged(existing)
        }
        let trip = Trip(day: day, workplace: workplace, createdVia: createdVia)
        context.insert(trip)
        try context.save()
        // Undo is only on Today, so it must not remove a trip added in the calendar.
        if createdVia == .today { lastLog = trip }
        return .created(trip)
    }

    /// Removes the last trip logged on Today, if it still exists.
    func undoLastLog() throws {
        guard let trip = lastLog else { return }
        lastLog = nil
        // Already deleted elsewhere (e.g. the day editor) means nothing to undo.
        guard trip.modelContext != nil, !trip.isDeleted else { return }
        context.delete(trip)
        try context.save()
    }

    // MARK: Reading

    /// All trips on the day `dayKey` ("2026-11-09").
    func trips(on dayKey: String) throws -> [Trip] {
        let descriptor = FetchDescriptor<Trip>(
            predicate: #Predicate { $0.dayKey == dayKey },
            sortBy: [SortDescriptor(\.createdAt)]
        )
        return try context.fetch(descriptor)
    }

    // MARK: Editing

    /// Sets the round trips that day (1–3) and resets bridge crossings to
    /// there and back for each, so the two can't drift apart. More than one
    /// needs a note, because extra trips only count with a real reason.
    func setTripCount(_ count: Int, note: String, for trip: Trip) throws {
        let note = note.trimmingCharacters(in: .whitespacesAndNewlines)
        if count > 1 && note.isEmpty { throw TripError.missingNote }
        trip.note = note.isEmpty ? nil : note
        trip.tripCount = min(max(count, 1), 3)
        trip.bridgePassages = trip.bridge == nil ? 0 : 2 * trip.tripCount
        try context.save()
    }

    /// Saves edits views made directly to a trip's properties (km, note, reimbursed).
    func save() throws {
        try context.save()
    }

    func delete(_ trip: Trip) throws {
        context.delete(trip)
        try context.save()
    }

    // MARK: Triangular driving

    /// Whether to ask if the user went home between the day's jobs. Only for
    /// two or more jobs that count, with one round trip to each.
    func asksWentHome(for trips: [Trip]) -> Bool {
        let counted = trips.filter { !$0.reimbursed }
        return counted.count > 1 && counted.allSatisfy { $0.tripCount == 1 }
    }

    /// The day's answer. `nil` until given, and again after adding a job.
    func wentHomeBetween(_ trips: [Trip]) -> Bool? {
        let counted = trips.filter { !$0.reimbursed }
        if counted.allSatisfy({ $0.wentHomeBetween == true }) { return true }
        if counted.allSatisfy({ $0.wentHomeBetween == false }) { return false }
        return nil
    }

    /// Saves the answer on all of the day's trips, so they can't disagree.
    func setWentHomeBetween(_ answer: Bool, for trips: [Trip]) throws {
        for trip in trips { trip.wentHomeBetween = answer }
        try context.save()
    }

    // MARK: Backfill

    /// How many of `dates` `bulkInsert` would add and skip, without changing anything.
    func previewBulkInsert(workplace: Workplace, dates: [Date]) throws -> BulkResult {
        let (newDays, skipped) = try split(dates, for: workplace)
        return BulkResult(inserted: newDays.count, skipped: skipped)
    }

    /// Logs `workplace` on each of `dates`, skipping days it already has, in
    /// a single save. All new trips share `batchID` so `undoBatch` can remove them.
    @discardableResult
    func bulkInsert(workplace: Workplace, dates: [Date], batchID: UUID) throws -> BulkResult {
        let (newDays, skipped) = try split(dates, for: workplace)
        for day in newDays {
            context.insert(Trip(day: day, workplace: workplace, createdVia: .backfill, backfillBatchID: batchID))
        }
        do {
            try context.save()
        } catch {
            // Otherwise a second try would count the unsaved trips as logged.
            context.rollback()
            throw error
        }
        return BulkResult(inserted: newDays.count, skipped: skipped)
    }

    /// Deletes every trip from one backfill, in a single save.
    func undoBatch(_ batchID: UUID) throws {
        // Optional comparison: backfillBatchID is nil for trips logged one by one.
        let id: UUID? = batchID
        // Fetch and delete each, not delete(model:where:): a batch delete skips
        // the loaded objects, so workplace.trips could still list them.
        let trips = try context.fetch(FetchDescriptor<Trip>(predicate: #Predicate { $0.backfillBatchID == id }))
        for trip in trips { context.delete(trip) }
        try context.save()
    }

    // MARK: Helpers

    /// That workplace's trip on `dayKey`, if any.
    private func trip(for workplace: Workplace, dayKey: String) throws -> Trip? {
        let workplaceID: UUID? = workplace.id
        var descriptor = FetchDescriptor<Trip>(
            predicate: #Predicate { $0.dayKey == dayKey && $0.workplace?.id == workplaceID }
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first
    }

    /// Splits `dates` into one date per new day and a count of days already
    /// logged for `workplace` (or repeated in `dates`).
    private func split(_ dates: [Date], for workplace: Workplace) throws -> (newDays: [Date], skipped: Int) {
        let calendar = DayCalendar.copenhagen
        // The workplace's existing days, read once rather than queried per date.
        var seen = Set((workplace.trips ?? []).map(\.dayKey))
        var newDays: [Date] = []
        for date in dates where seen.insert(calendar.dayKey(date)).inserted {
            newDays.append(date)
        }
        return (newDays, dates.count - newDays.count)
    }
}
