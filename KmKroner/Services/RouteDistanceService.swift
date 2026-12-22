//
//  RouteDistanceService.swift
//  KmKroner
//

import CoreLocation
import Foundation

/// Works out the round-trip km between home and a workplace.
final class RouteDistanceService {
    /// Why there is no distance, in words the screen can show.
    enum RouteError: LocalizedError {
        case couldNotCalculate

        var errorDescription: String? {
            switch self {
            case .couldNotCalculate: "Couldn’t calculate the route. Enter the km manually."
            }
        }
    }

    private let provider: any RouteProviding
    /// Distances already looked up. Emptied when the app closes.
    private var savedKm: [String: Double] = [:]

    init(provider: any RouteProviding) {
        self.provider = provider
    }

    /// Home → work → home in whole km, as SKAT's forms use.
    /// Asks the map only once per pair of places, unless `recalculate` is true.
    func roundTripKm(
        home: CLLocationCoordinate2D,
        work: CLLocationCoordinate2D,
        recalculate: Bool = false
    ) async throws(RouteError) -> Double {
        // A new address gives a new key, so it is always looked up.
        let key = "\(home.latitude),\(home.longitude) to \(work.latitude),\(work.longitude)"
        if !recalculate, let km = savedKm[key] {
            return km
        }

        do {
            let there = try await provider.drivingDistance(from: home, to: work)
            let back = try await provider.drivingDistance(from: work, to: home)
            // Round the sum, not each way, or the rounding errors add up.
            let km = ((there + back) / 1000).rounded()
            savedKm[key] = km
            return km
        } catch {
            // Whatever went wrong on the map, the user's next step is the same.
            throw .couldNotCalculate
        }
    }
}
