//
//  RootTabView.swift
//  KmKroner
//

import SwiftUI

/// The app's root: a tab bar with one `NavigationStack` per tab.
struct RootTabView: View {
    @Environment(AppModel.self) private var appModel
    @Environment(TripStore.self) private var trips

    var body: some View {
        // Needed for the $ below; @Environment alone gives no bindings.
        @Bindable var appModel = appModel

        TabView(selection: $appModel.selectedTab) {
            ForEach(AppTab.allCases) { tab in
                Tab(tab.title, systemImage: tab.systemImage, value: tab) {
                    content(for: tab)
                }
            }
        }
    }

    @ViewBuilder
    private func content(for tab: AppTab) -> some View {
        switch tab {
        case .today: TodayView(model: TodayViewModel(store: trips))
        case .calendar: CalendarView()
        case .summary: SummaryView()
        case .settings: SettingsView()
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    RootTabView()
        .environment(AppModel())
}
#endif
