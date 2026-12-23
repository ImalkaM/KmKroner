//
//  WorkplaceColor.swift
//  KmKroner
//

import SwiftUI

/// The colours a workplace can have. The name is what `Workplace.colorTag` stores.
enum WorkplaceColor: String, CaseIterable {
    case blue, teal, green, orange, red, indigo, purple, brown

    /// An unknown name falls back to blue instead of failing.
    init(tag: String?) {
        self = WorkplaceColor(rawValue: tag ?? "") ?? .blue
    }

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
