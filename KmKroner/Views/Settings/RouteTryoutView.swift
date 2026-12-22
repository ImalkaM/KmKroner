//
//  RouteTryoutView.swift
//  KmKroner
//

#if DEBUG
import CoreLocation
import SwiftUI

/// Temporary screen for checking real distances; the workplace editor (T2.4c) replaces it.
struct RouteTryoutView: View {
    @State private var home: PickedAddress?
    @State private var work: PickedAddress?
    @State private var isPickingHome = false
    @State private var isPickingWork = false
    @State private var isCalculating = false
    @State private var result = ""
    @State private var routes = RouteDistanceService(provider: MapKitRouteProvider())

    var body: some View {
        List {
            Section("Addresses") {
                Button(home?.formattedAddress ?? "Pick home") { isPickingHome = true }
                Button(work?.formattedAddress ?? "Pick workplace") { isPickingWork = true }
            }
            Section("Round trip") {
                Button("Calculate") {
                    // A button can't wait, so the waiting happens in a Task.
                    Task { await calculate() }
                }
                .disabled(home == nil || work == nil)
                if isCalculating {
                    ProgressView()
                } else {
                    Text(result)
                }
            }
        }
        // No changes while calculating, so the result always fits the addresses shown.
        .disabled(isCalculating)
        .navigationTitle("Try a route")
        .sheet(isPresented: $isPickingHome) {
            AddressSearchView(onPick: { address in
                home = address
                result = ""
            })
        }
        .sheet(isPresented: $isPickingWork) {
            AddressSearchView(onPick: { address in
                work = address
                result = ""
            })
        }
    }

    private func calculate() async {
        guard let home, let work else { return }
        isCalculating = true
        do {
            let km = try await routes.roundTripKm(
                home: CLLocationCoordinate2D(latitude: home.latitude, longitude: home.longitude),
                work: CLLocationCoordinate2D(latitude: work.latitude, longitude: work.longitude)
            )
            result = "\(Int(km)) km"
        } catch {
            result = error.localizedDescription
        }
        isCalculating = false
    }
}

#Preview {
    NavigationStack { RouteTryoutView() }
}
#endif
