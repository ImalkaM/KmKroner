//
//  MockRouteProvider.swift
//  KmKronerTests
//

import CoreLocation
@testable import KmKroner

/// A fake map: the test decides the distance, so no network is needed.
@MainActor
final class MockRouteProvider: RouteProviding {
    /// What to answer for a start and an end.
    private let answer: (CLLocationCoordinate2D, CLLocationCoordinate2D) throws -> CLLocationDistance
    /// How many times it was asked.
    private(set) var requestCount = 0

    init(answer: @escaping (CLLocationCoordinate2D, CLLocationCoordinate2D) throws -> CLLocationDistance) {
        self.answer = answer
    }

    func drivingDistance(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) async throws -> CLLocationDistance {
        requestCount += 1
        return try answer(start, end)
    }
}
