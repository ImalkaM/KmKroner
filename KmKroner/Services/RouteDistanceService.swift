//
//  RouteDistanceService.swift
//  KmKroner
//

import CoreLocation

/// Works out the round-trip km between home and a workplace.
final class RouteDistanceService {
    private let provider: any RouteProviding

    init(provider: any RouteProviding) {
        self.provider = provider
    }

    /// Home → work → home in whole km, as SKAT's forms use.
    func roundTripKm(home: CLLocationCoordinate2D, work: CLLocationCoordinate2D) async throws -> Double {
        let there = try await provider.drivingDistance(from: home, to: work)
        let back = try await provider.drivingDistance(from: work, to: home)
        // Round the sum, not each way, or the rounding errors add up.
        return ((there + back) / 1000).rounded()
    }
}
