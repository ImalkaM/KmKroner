//
//  CalendarView.swift
//  KmKroner
//

import SwiftUI

/// The day whose sheet is open. `.sheet(item:)` needs an `Identifiable` value.
private struct OpenDay: Identifiable {
    let date: Date
    var id: Date { date }
}

/// The month calendar of worked days.
struct CalendarView: View {
    @State private var model = CalendarViewModel()
    @State private var openDay: OpenDay?
    @State private var isBackfilling = false
    /// The backfill the "days added" message is about.
    @State private var lastBackfill: Backfill?
    @State private var errorMessage: String?
    @Environment(TripStore.self) private var store
    @Environment(HomeStore.self) private var homes
    @Environment(\.scenePhase) private var scenePhase

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    header
                    MonthTrips(month: model.month, today: model.today) { day in
                        openDay = OpenDay(date: day)
                    }
                }
                .padding()
                // Makes the gaps between the days swipeable too.
                .contentShape(.rect)
                .gesture(swipe)
            }
            // Unlike an overlay, this lets the last rows scroll clear of the message.
            .safeAreaInset(edge: .bottom) {
                if let lastBackfill {
                    UndoMessage(
                        text: lastBackfill.dayCount == 1 ? "1 day added" : "\(lastBackfill.dayCount) days added",
                        undoTitle: "Undo all",
                        onUndo: { undo(lastBackfill) },
                        onClose: { self.lastBackfill = nil }
                    )
                }
            }
            .animation(.default, value: lastBackfill?.batchID)
            .navigationTitle("Calendar")
            .saveErrorAlert($errorMessage)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Add past days", systemImage: "calendar.badge.plus") { isBackfilling = true }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Today") { model.showCurrentMonth() }
                        .disabled(model.isCurrentMonth)
                }
            }
            .sheet(isPresented: $isBackfilling) {
                BackfillView(model: BackfillViewModel(store: store, homes: homes)) { backfill in
                    model.showMonth(of: backfill.startDate)
                    lastBackfill = backfill
                }
            }
            .sheet(item: $openDay) { openDay in
                DayEditorView(day: openDay.date)
            }
            .task(id: scenePhase) {
                while !Task.isCancelled {
                    model.refreshToday()
                    try? await Task.sleep(for: .seconds(60))
                }
            }
        }
    }

    private func undo(_ backfill: Backfill) {
        do {
            try store.undoBatch(backfill.batchID)
            lastBackfill = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private var header: some View {
        HStack {
            Text(DayCalendar.copenhagen.monthText(model.month))
                .font(.title2.bold())
            Spacer()
            Button { model.showPreviousMonth() } label: {
                arrow("Previous month", systemImage: "chevron.left")
            }
            Button { model.showNextMonth() } label: {
                arrow("Next month", systemImage: "chevron.right")
            }
            .disabled(model.isCurrentMonth)
        }
    }

    private func arrow(_ title: LocalizedStringKey, systemImage: String) -> some View {
        Label(title, systemImage: systemImage)
            .labelStyle(.iconOnly)
            // Inside the button, so the whole square can be tapped.
            .frame(minWidth: 44, minHeight: 44)
            .contentShape(.rect)
    }

    private var swipe: some Gesture {
        DragGesture(minimumDistance: 30)
            .onEnded { drag in
                let distance = drag.translation
                // Mostly up or down is scrolling, not a swipe.
                guard abs(distance.width) > abs(distance.height) else { return }
                if distance.width > 0 {
                    model.showPreviousMonth()
                } else {
                    model.showNextMonth()
                }
            }
    }
}

#if DEBUG
#Preview(traits: .sampleData) {
    CalendarView()
}
#endif
