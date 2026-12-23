//
//  AppModel.swift
//  KmKroner
//

import Observation

/// App-wide UI state, shared through the environment.
@Observable
final class AppModel {
    /// Kept here so other parts of the app can switch tabs, e.g. a notification.
    var selectedTab: AppTab = .today
}

/// The tabs, with their titles and icons.
enum AppTab: String, Hashable, CaseIterable, Identifiable {
    case today
    case calendar
    case summary
    case settings

    var id: Self { self }

    var title: String {
        switch self {
        case .today: "Today"
        case .calendar: "Calendar"
        case .summary: "Summary"
        case .settings: "Settings"
        }
    }

    /// SF Symbol names.
    var systemImage: String {
        switch self {
        case .today: "car"
        case .calendar: "calendar"
        case .summary: "chart.bar"
        case .settings: "gearshape"
        }
    }
}
