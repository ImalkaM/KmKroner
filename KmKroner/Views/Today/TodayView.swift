//
//  TodayView.swift
//  KmKroner
//

import SwiftData
import SwiftUI

/// One tap logs today's drive to a workplace.
struct TodayView: View {
    @State var model: TodayViewModel
    @Query(sort: \Workplace.name) private var workplaces: [Workplace]
    @Environment(WorkplaceStore.self) private var store
    @Environment(HomeStore.self) private var homes
    @Environment(\.scenePhase) private var scenePhase
    @State private var isAdding = false

    var body: some View {
        let active = model.active(workplaces)
        let trips = model.todaysTrips(at: workplaces)
        NavigationStack {
            ScrollView {
                VStack {
                    TodayHeader(today: model.today)
                        .padding(.bottom, 8)
                    ForEach(active) { workplace in
                        let trip = model.todaysTrip(for: workplace)
                        LogButton(
                            workplace: workplace,
                            trip: trip,
                            onLog: { model.log(workplace) },
                            onSetTripCount: { count in
                                if let trip { model.setTripCount(count, for: trip) }
                            },
                            onSetReimbursed: { reimbursed in
                                if let trip { model.setReimbursed(reimbursed, for: trip) }
                            },
                            onRemove: { if let trip { model.remove(trip) } }
                        )
                    }
                    if model.asksWentHome(for: trips) {
                        WentHomeQuestion(answer: model.wentHomeBetween(trips)) { answer in
                            model.setWentHomeBetween(answer, for: trips)
                        }
                        .padding(.top, 16)
                    }
                }
                // Without this, an empty list has no width and squeezes the overlay.
                .frame(maxWidth: .infinity)
                .padding()
            }
            .overlay {
                if active.isEmpty {
                    ContentUnavailableView {
                        Label("Where do you drive to?", systemImage: "building.2")
                    } description: {
                        Text("Add a workplace, then log each day with one tap.")
                    } actions: {
                        Button("Add workplace") { isAdding = true }
                            .buttonStyle(.borderedProminent)
                    }
                }
            }
            .overlay(alignment: .bottom) {
                // Without a context, the trip was removed in the calendar.
                if let justLogged = model.justLogged, justLogged.modelContext != nil {
                    UndoMessage(text: "Logged \(justLogged.workplace?.name ?? "")", onUndo: model.undo)
                }
            }
            .animation(.default, value: model.justLogged)
            .sensoryFeedback(.success, trigger: model.justLogged) { _, new in new != nil }
            // Starts over for each new trip.
            .task(id: model.justLogged) {
                try? await Task.sleep(for: .seconds(5))
                if !Task.isCancelled { model.hideUndo() }
            }
            // Runs again when the app is reopened, so a new day starts unlogged.
            .task(id: scenePhase) {
                while !Task.isCancelled {
                    model.refreshToday()
                    try? await Task.sleep(for: .seconds(60))
                }
            }
            .sheet(isPresented: $isAdding) {
                WorkplaceFormView(model: WorkplaceFormViewModel(store: store, homes: homes))
            }
            .sheet(item: $model.extraTrips) { ExtraTripsView(extraTrips: $0) }
            .navigationTitle("Today")
            .saveErrorAlert($model.errorMessage)
        }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    // Creates TodayView with its model.
    RootTabView()
        .environment(AppModel())
}
#endif
