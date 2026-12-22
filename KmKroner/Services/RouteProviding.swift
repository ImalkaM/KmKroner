//
//  RouteProviding.swift
//  KmKroner
//

import CoreLocation

/// Something that knows how far it is to drive from one place to another.
// A protocol so tests can use a fake; the app will use Apple Maps (T2.2b).
protocol RouteProviding {
    /// The driving distance one way, in metres.
    func drivingDistance(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) async throws -> CLLocationDistance
}
