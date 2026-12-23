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

    init(provider: any RouteProviding) {
        self.provider = provider
    }

    /// Home → work → home in whole km, as SKAT's forms use.
    func roundTripKm(
        home: CLLocationCoordinate2D,
        work: CLLocationCoordinate2D
    ) async throws(RouteError) -> Double {
        do {
            let there = try await provider.drivingDistance(from: home, to: work)
            let back = try await provider.drivingDistance(from: work, to: home)
            // Round the sum, not each way, or the rounding errors add up.
            return ((there + back) / 1000).rounded()
        } catch {
            // Whatever went wrong on the map, the user's next step is the same.
            throw .couldNotCalculate
        }
    }
}
