//
//  MapKitRouteProvider.swift
//  KmKroner
//

import CoreLocation
import MapKit

/// Gets driving distances from Apple Maps. Needs a network, but no location permission.
final class MapKitRouteProvider: RouteProviding {
    func drivingDistance(
        from start: CLLocationCoordinate2D,
        to end: CLLocationCoordinate2D
    ) async throws -> CLLocationDistance {
        let request = MKDirections.Request()
        request.source = mapItem(at: start)
        request.destination = mapItem(at: end)
        request.transportType = .automobile

        let response = try await MKDirections(request: request).calculate()
        // We only ask for one route, so the first is the one Apple recommends.
        guard let route = response.routes.first else {
            throw MKError(.directionsNotFound)
        }
        return route.distance
    }

    /// MapKit wants a map item, not a bare coordinate.
    private func mapItem(at coordinate: CLLocationCoordinate2D) -> MKMapItem {
        // MKPlacemark is deprecated from iOS 26; fine while the app targets iOS 18.
        MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
    }
}
