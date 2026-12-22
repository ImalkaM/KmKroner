//
//  RouteDistanceTests.swift
//  KmKronerTests
//

import CoreLocation
import Testing
@testable import KmKroner

/// Tests for the driving distance between home and a workplace.
@MainActor
struct RouteDistanceTests {
    let home = CLLocationCoordinate2D(latitude: 56.15, longitude: 10.20)
    let work = CLLocationCoordinate2D(latitude: 56.04, longitude: 9.93)

    /// The way home can be longer, e.g. because of one-way streets.
    @Test func eachDirectionHasItsOwnDistance() async throws {
        let provider = MockRouteProvider { start, _ in
            start.latitude == home.latitude ? 23_400 : 23_600
        }

        #expect(try await provider.drivingDistance(from: home, to: work) == 23_400)
        #expect(try await provider.drivingDistance(from: work, to: home) == 23_600)
        #expect(provider.requestCount == 2)
    }
}
