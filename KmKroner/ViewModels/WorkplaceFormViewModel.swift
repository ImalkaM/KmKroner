//
//  WorkplaceFormViewModel.swift
//  KmKroner
//

import Foundation
import Observation

/// What the user has filled in on the workplace form, for adding or editing.
// Holds copies, so the workplace only changes on Save and Cancel really cancels.
@Observable
final class WorkplaceFormViewModel {
    var name = ""
    var employer = ""
    /// Home → work → home. `nil` while the field is empty.
    var roundTripKm: Double? {
        didSet {
            // A number the user typed is no longer the one measured from the route.
            if roundTripKm != oldValue && distanceSource == .route {
                distanceSource = .manual
            }
        }
    }
    /// Where the km came from.
    var distanceSource = DistanceSource.manual
    /// The address the user just picked, or `nil` if they haven't picked a new one.
    var newAddress: PickedAddress?
    /// The toll bridge on the way, or `nil` when there is none.
    var bridge: Bridge?
    /// Whether the employer pays for the driving. New trips start with this answer.
    var employerPays = false
    var color = WorkplaceColor.blue
    /// Why saving failed, in words the form can show.
    private(set) var errorMessage: String?

    private let store: WorkplaceStore
    /// The workplace being edited, or `nil` when adding a new one.
    private let workplace: Workplace?

    init(store: WorkplaceStore, workplace: Workplace? = nil) {
        self.store = store
        self.workplace = workplace
        if let workplace {
            name = workplace.name
            employer = workplace.employer ?? ""
            roundTripKm = workplace.roundTripKm
            // After the km, because setting the km can change the source.
            distanceSource = workplace.distanceSource
            bridge = workplace.bridge
            employerPays = workplace.defaultReimbursed
            color = WorkplaceColor(rawValue: workplace.colorTag) ?? .blue
        }
    }

    var isNew: Bool { workplace == nil }

    /// The address to show: the new one if picked, otherwise the saved one. Empty when there is none.
    var addressText: String {
        newAddress?.formattedAddress ?? workplace?.formattedAddress ?? ""
    }

    /// Needs a name, and km above 0 so no trip is logged as 0 km by mistake.
    var canSave: Bool {
        !trimmedName.isEmpty && (roundTripKm ?? 0) > 0
    }

    private var trimmedName: String {
        name.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Adds or updates the workplace. Returns whether it worked, so the form knows if it can close.
    func save() -> Bool {
        guard canSave, let roundTripKm else { return false }
        let trimmedEmployer = employer.trimmingCharacters(in: .whitespacesAndNewlines)

        let target = workplace ?? Workplace(name: trimmedName, roundTripKm: roundTripKm)
        target.name = trimmedName
        target.employer = trimmedEmployer.isEmpty ? nil : trimmedEmployer
        if let newAddress {
            target.formattedAddress = newAddress.formattedAddress
            target.latitude = newAddress.latitude
            target.longitude = newAddress.longitude
        }
        if target.roundTripKm != roundTripKm {
            target.distanceUpdatedAt = .now
        }
        // Logged trips keep their own km; this only counts for new ones.
        target.roundTripKm = roundTripKm
        target.distanceSource = distanceSource
        target.bridge = bridge
        target.defaultReimbursed = employerPays
        target.colorTag = color.rawValue

        do {
            if isNew {
                try store.add(target)
            } else {
                try store.save()
            }
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }
}
