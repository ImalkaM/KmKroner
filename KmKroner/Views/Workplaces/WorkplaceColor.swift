//
//  WorkplaceColor.swift
//  KmKroner
//

import SwiftUI

/// The colours a workplace can have. The name is what `Workplace.colorTag` stores.
enum WorkplaceColor: String, CaseIterable {
    case blue, teal, green, orange, red, indigo, purple, brown

    var color: Color {
        switch self {
        case .blue: .blue
        case .teal: .teal
        case .green: .green
        case .orange: .orange
        case .red: .red
        case .indigo: .indigo
        case .purple: .purple
        case .brown: .brown
        }
    }
}
