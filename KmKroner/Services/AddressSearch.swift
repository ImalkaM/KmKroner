//
//  AddressSearch.swift
//  KmKroner
//

import Contacts
import MapKit
import Observation

/// One search suggestion, e.g. "Søndergade 1" / "8000 Aarhus C, Danmark".
struct AddressSuggestion: Identifiable {
    let id = UUID()
    let title: String
    let subtitle: String
    fileprivate let completion: MKLocalSearchCompletion

    /// The default completion is empty, for previews and tests that never look it up.
    init(title: String, subtitle: String, completion: MKLocalSearchCompletion = .init()) {
        self.title = title
        self.subtitle = subtitle
        self.completion = completion
    }
}

/// Address autocomplete for Danish addresses, on Apple Maps. Needs no location permission.
// NSObject because MKLocalSearchCompleter reports through an Objective-C delegate.
@Observable
final class AddressSearch: NSObject {
    /// Where the search is now. One enum, so the screen can't show two states at once.
    enum Phase {
        case idle
        case searching
        case results([AddressSuggestion])
        case noMatch
        /// MapKit couldn't answer, usually because there's no network.
        case failed
        /// Looking up the full address of the tapped suggestion.
        case resolving
        case picked(PickedAddress)
    }

    /// What the user typed. Changes reach MapKit 250 ms after typing stops.
    var query = "" {
        // SwiftUI can write the same text again, e.g. when the field loses focus.
        didSet { if query != oldValue { scheduleSearch() } }
    }
    private(set) var phase = Phase.idle

    /// Biases results to Denmark, Bornholm included. A bias, not a filter.
    static let denmark = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 56.2, longitude: 11.6),
        span: MKCoordinateSpan(latitudeDelta: 3.6, longitudeDelta: 8.6)
    )

    @ObservationIgnored private let completer = MKLocalSearchCompleter()
    @ObservationIgnored private var pending: Task<Void, Never>?
    /// The text MapKit was last asked about.
    @ObservationIgnored private var submitted = ""
    /// The latest suggestions, for going back from a picked address.
    @ObservationIgnored private var lastSuggestions: [AddressSuggestion] = []
    /// The text `lastSuggestions` belongs to.
    @ObservationIgnored private var answered = ""
    /// The newest lookup, so a slower, older one can't replace it.
    @ObservationIgnored private var latestPick = UUID()
    private let debounce: Duration

    init(debounce: Duration = .milliseconds(250)) {
        self.debounce = debounce
        super.init()
        completer.resultTypes = .address
        completer.region = Self.denmark
        completer.delegate = self
    }

    /// Looks up a tapped suggestion and moves to `.picked` for the user to confirm.
    func pick(_ suggestion: AddressSuggestion) async {
        pending?.cancel()
        completer.cancel()
        // A search we just stopped never got its answer, so allow asking again.
        if submitted != answered { forgetSubmitted() }
        let id = UUID()
        latestPick = id
        phase = .resolving
        let result: Phase
        do {
            result = .picked(try await resolve(suggestion))
        } catch {
            result = Self.phase(for: error)
        }
        // Typing during the lookup starts a new search; don't overwrite it.
        guard id == latestPick, case .resolving = phase else { return }
        phase = result
    }

    /// Goes back from a picked address to the suggestions, or searches if the text has changed since.
    func searchAgain() {
        guard query.trimmingCharacters(in: .whitespacesAndNewlines) == answered else { return retry() }
        phase = Self.phase(for: lastSuggestions)
    }

    /// Repeats the search after a failure.
    func retry() {
        forgetSubmitted()
        phase = .idle
        submit(query.trimmingCharacters(in: .whitespacesAndNewlines))
    }

    /// The phase for MapKit's suggestions.
    static func phase(for suggestions: [AddressSuggestion]) -> Phase {
        suggestions.isEmpty ? .noMatch : .results(suggestions)
    }

    /// The phase for MapKit's error. It reports "no match" as an error too.
    static func phase(for error: any Error) -> Phase {
        (error as? MKError)?.code == .placemarkNotFound ? .noMatch : .failed
    }

    /// Looks up the full address and coordinate of a suggestion.
    private func resolve(_ suggestion: AddressSuggestion) async throws -> PickedAddress {
        let request = MKLocalSearch.Request(completion: suggestion.completion)
        request.resultTypes = .address
        request.region = Self.denmark
        let response = try await MKLocalSearch(request: request).start()
        guard let item = response.mapItems.first else { throw MKError(.placemarkNotFound) }
        return PickedAddress(mapItem: item)
    }

    // Debounce by cancelling the previous wait: only the last keystroke reaches MapKit,
    // which also keeps us under its request throttling.
    private func scheduleSearch() {
        pending?.cancel()
        let text = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else {
            completer.cancel()
            forgetSubmitted()
            phase = .idle
            return
        }
        pending = Task { [weak self, debounce] in
            try? await Task.sleep(for: debounce)
            guard !Task.isCancelled else { return }
            self?.submit(text)
        }
    }

    /// Lets the same text be searched again. MapKit may ignore text it already has.
    private func forgetSubmitted() {
        completer.queryFragment = ""
        submitted = ""
    }

    private func submit(_ text: String) {
        // MapKit doesn't answer twice for the same text, so we'd wait forever.
        guard !text.isEmpty, text != submitted else { return }
        submitted = text
        // Old results stay up until the new ones arrive, so the list doesn't flicker.
        if case .results = phase {} else { phase = .searching }
        completer.queryFragment = text
    }

    /// Shows MapKit's answer, unless the user has cleared the field or picked an address.
    private func receive(_ newPhase: Phase, suggestions: [AddressSuggestion] = []) {
        switch phase {
        case .idle, .resolving, .picked: return
        case .searching, .results, .noMatch, .failed: break
        }
        lastSuggestions = suggestions
        answered = submitted
        phase = newPhase
    }
}

// The delegate protocol has no actor annotation, so these are nonisolated;
// MapKit calls them on the main thread, which assumeIsolated checks.
extension AddressSearch: MKLocalSearchCompleterDelegate {
    nonisolated func completerDidUpdateResults(_ completer: MKLocalSearchCompleter) {
        MainActor.assumeIsolated {
            let suggestions = self.completer.results.map {
                AddressSuggestion(title: $0.title, subtitle: $0.subtitle, completion: $0)
            }
            receive(Self.phase(for: suggestions), suggestions: suggestions)
        }
    }

    nonisolated func completer(_ completer: MKLocalSearchCompleter, didFailWithError error: any Error) {
        MainActor.assumeIsolated {
            receive(Self.phase(for: error))
        }
    }
}

private extension PickedAddress {
    init(mapItem: MKMapItem) {
        // placemark is deprecated from iOS 26; fine while the app targets iOS 18.
        let placemark = mapItem.placemark
        self.init(
            postalAddress: placemark.postalAddress ?? CNPostalAddress(),
            coordinate: placemark.coordinate,
            fallbackName: mapItem.name ?? ""
        )
    }
}
