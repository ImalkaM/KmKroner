//
//  MoveHomeViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// What the user has filled in on the "set home" form, and how to save it.
@Observable
final class MoveHomeViewModel {
    /// The address the user picked, if any.
    var address: PickedAddress?
    /// The first day at that address.
    var moveDate: Date
    /// Why saving failed, in words the form can show.
    private(set) var errorMessage: String?

    private let store: HomeStore

    init(store: HomeStore, isFirstHome: Bool) {
        self.store = store
        if isFirstHome {
            // From last year, which is the year people report to SKAT in spring.
            let year = DayCalendar.copenhagen.incomeYear(of: .now) - 1
            moveDate = DayCalendar.copenhagen.date(fromDayKey: "\(year)-01-01")!
        } else {
            moveDate = .now
        }
    }

    var canSave: Bool { address != nil }

    /// Saves the new home. Returns whether it worked, so the form knows if it can close.
    func save() -> Bool {
        guard let address else { return false }
        let home = HomeAddress(
            label: "Home",
            formattedAddress: address.formattedAddress,
            latitude: address.latitude,
            longitude: address.longitude,
            validFrom: moveDate
        )
        do {
            try store.moveHome(to: home, from: moveDate)
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
