//
//  WorkplaceFormViewModel.swift
//  KmKroner
//

import CoreLocation
import Foundation
import Observation

/// The workplace form's values. Copies, so nothing changes until Save.
@Observable
final class WorkplaceFormViewModel {
    var name = ""
    var employer = ""
    /// Home → work → home.
    var roundTripKm: Double? {
        didSet {
            // A typed number is no longer the measured one.
            if roundTripKm != oldValue && distanceSource == .route {
                distanceSource = .manual
            }
        }
    }
    var distanceSource = DistanceSource.manual
    var newAddress: PickedAddress?
    var bridge: Bridge?
    /// New trips start with this answer.
    var employerPays = false
    var color = WorkplaceColor.blue
    var changesEarlierTrips = false
    var changeTripsFrom = Date.now
    private(set) var errorMessage: String?
    private(set) var isMeasuring = false
    private(set) var measuringError: String?

    private let store: WorkplaceStore
    private let homes: HomeStore
    private let routes: RouteDistanceService
    /// `nil` when adding a new one.
    private let workplace: Workplace?

    init(
        store: WorkplaceStore,
        homes: HomeStore,
        routes: RouteDistanceService = RouteDistanceService(provider: MapKitRouteProvider()),
        workplace: Workplace? = nil
    ) {
        self.store = store
        self.homes = homes
        self.routes = routes
        self.workplace = workplace
        if let workplace {
            name = workplace.name
            employer = workplace.employer ?? ""
            roundTripKm = workplace.roundTripKm
            // After the km, because setting the km can reset the source.
            distanceSource = workplace.distanceSource
            bridge = workplace.bridge
            employerPays = workplace.defaultReimbursed
            color = WorkplaceColor(rawValue: workplace.colorTag) ?? .blue
            // Trips from before a move started at another address, so this km doesn't fit them.
            let firstTrip = trips.map(\.date).min() ?? .now
            let movedIn = (try? homes.current())?.validFrom ?? firstTrip
            changeTripsFrom = max(firstTrip, movedIn)
        }
    }

    var isNew: Bool { workplace == nil }

    var addressText: String {
        newAddress?.formattedAddress ?? workplace?.formattedAddress ?? ""
    }

    /// Km must be above 0, or trips would be logged as 0 km.
    var canSave: Bool {
        !trimmedName.isEmpty && (roundTripKm ?? 0) > 0 && !isMeasuring
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    private var trips: [Trip] { workplace?.trips ?? [] }

    /// Logged days show the workplace's address, so they get a new one too.
    var changesAddressOfTrips: Bool { newAddress != nil && !trips.isEmpty }

    var canChangeEarlierTrips: Bool {
        !trips.isEmpty && roundTripKm != workplace?.roundTripKm
    }

    var earlierTripCount: Int {
        let start = DayCalendar.copenhagen.startOfDay(changeTripsFrom)
        return trips.filter { $0.date >= start }.count
    }

    var hasHome: Bool { (try? homes.current()) != nil }

    var canMeasure: Bool { coordinate != nil && hasHome }

    private var coordinate: CLLocationCoordinate2D? {
        if let newAddress {
            return CLLocationCoordinate2D(latitude: newAddress.latitude, longitude: newAddress.longitude)
        }
        guard let workplace, !workplace.formattedAddress.isEmpty else { return nil }
        return workplace.coordinate
    }

    /// Also measures the km, unless the user typed their own.
    func pickAddress(_ address: PickedAddress) async {
        newAddress = address
        if roundTripKm == nil || distanceSource == .route {
            // If measuring fails, the old address's km must not stay.
            roundTripKm = nil
            await measureRoute()
        }
    }

    /// Fills in the km from the current home.
    func measureRoute() async {
        guard let coordinate, let home = try? homes.current() else { return }
        isMeasuring = true
        measuringError = nil
        do {
            let km = try await routes.roundTripKm(home: home.coordinate, work: coordinate, recalculate: true)
            roundTripKm = km
            distanceSource = .route
        } catch {
            measuringError = error.localizedDescription
        }
        isMeasuring = false
    }

    /// Returns whether it worked, so the form knows if it can close.
    func save() -> Bool {
        guard canSave, let roundTripKm else { return false }
        let trimmedEmployer = employer.trimmingCharacters(in: .whitespacesAndNewlines)

        // Checked before the new km is set, or it would look unchanged.
        let updatesTrips = canChangeEarlierTrips && changesEarlierTrips

        let target = workplace ?? Workplace(name: trimmedName, roundTripKm: roundTripKm)
        target.name = trimmedName
        target.employer = trimmedEmployer.isEmpty ? nil : trimmedEmployer
        if let newAddress {
            target.formattedAddress = newAddress.formattedAddress
            target.latitude = newAddress.latitude
            target.longitude = newAddress.longitude
        }
        if target.roundTripKm != roundTripKm {
            target.distanceUpdatedAt = .now
        }
        target.roundTripKm = roundTripKm
        target.distanceSource = distanceSource
        target.bridge = bridge
        target.defaultReimbursed = employerPays
        target.colorTag = color.rawValue

        do {
            if isNew {
                try store.add(target)
            } else if updatesTrips {
                try store.applyKm(roundTripKm, to: target, from: changeTripsFrom)
            } else {
                try store.save()
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
