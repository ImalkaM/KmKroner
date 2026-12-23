//
//  DistanceText.swift
//  KmKroner
//

import SwiftUI

/// "50,5 km", or "2 × 50,5 km" for more than one round trip.
struct DistanceText: View {
    let km: Double
    let tripCount: Int

    var body: some View {
        if tripCount > 1 {
            Text("\(tripCount) × \(km, format: .number) km")
        } else {
            Text("\(km, format: .number) km")
        }
    }
}
