//
//  RouteDistanceTests.swift
//  KmKronerTests
//

import CoreLocation
import Foundation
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
    @Test(arguments: [
        (there: 23_400.0, back: 23_600.0, km: 47.0),
        // Rounding each way first would give 23 + 23 = 46.
        (there: 23_400.0, back: 23_400.0, km: 47.0),
        (there: 10_200.0, back: 10_200.0, km: 20.0),
    ])
    func roundTripAddsBothWaysThenRounds(there: Double, back: Double, km: Double) async throws {
        let provider = MockRouteProvider { start, _ in
            start.latitude == home.latitude ? there : back
        }
        let service = RouteDistanceService(provider: provider)

        #expect(try await service.roundTripKm(home: home, work: work) == km)
        #expect(provider.requestCount == 2)
    }

    /// Half a round trip is a wrong answer, so either failure fails the whole thing.
    @Test(arguments: [true, false])
    func failureOnEitherWayGivesOneClearError(failsOnWayThere: Bool) async {
        let provider = MockRouteProvider { start, _ in
            let isWayThere = start.latitude == home.latitude
            if isWayThere == failsOnWayThere { throw URLError(.notConnectedToInternet) }
            return 23_400
        }
        let service = RouteDistanceService(provider: provider)

        await #expect(throws: RouteDistanceService.RouteError.couldNotCalculate) {
            try await service.roundTripKm(home: home, work: work)
        }
    }
}
