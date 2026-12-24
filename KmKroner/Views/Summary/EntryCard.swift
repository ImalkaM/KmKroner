//
//  EntryCard.swift
//  KmKroner
//

import SwiftUI

/// One TastSelv entry, in the order TastSelv asks for it.
struct EntryCard: View {
    let entry: TastSelvEntry

    var body: some View {
        Section(entry.route.title) {
            LabeledContent("Period", value: periodText)
            addressRow("Home", address: entry.route.homeAddress)
            workAddresses
            days
            LabeledContent("Km per day") {
                if let km = entry.route.kmPerDay {
                    Text(km, format: .number)
                } else {
                    Text("TastSelv fills in the km")
                }
            }
            bridges
        }
    }

    /// Numbered like in TastSelv when there is more than one.
    @ViewBuilder
    private var workAddresses: some View {
        let workplaces = entry.route.workplaces
        if workplaces.count == 1 {
            addressRow("Work", address: workplaces[0].address)
        } else {
            ForEach(workplaces.indices, id: \.self) { index in
                addressRow("Work address \(index + 1)", address: workplaces[index].address)
            }
        }
    }

    /// Only the months with driving, and the total to compare with TastSelv's.
    @ViewBuilder
    private var days: some View {
        let daysPerMonth = entry.daysPerMonth
        ForEach(daysPerMonth.keys.sorted(), id: \.self) { month in
            LabeledContent(
                DayCalendar.copenhagen.monthName(month),
                value: daysPerMonth[month] ?? 0,
                format: .number
            )
        }
        LabeledContent("Total days", value: entry.dayCount, format: .number)
            .bold()
    }

    private var bridges: some View {
        ForEach(Bridge.allCases, id: \.self) { bridge in
            if let count = entry.bridgeDays[bridge] {
                LabeledContent("Days over \(bridge.name)", value: count, format: .number)
            }
        }
    }

    private func addressRow(_ label: LocalizedStringKey, address: String) -> some View {
        LabeledContent(label) {
            if address.isEmpty {
                Text("No address")
            } else {
                Text(address)
            }
        }
    }

    /// The first and last day driven, e.g. "5 Oct 2026 – 6 Nov 2026".
    private var periodText: String {
        let calendar = DayCalendar.copenhagen
        guard let first = calendar.date(fromDayKey: entry.firstDay),
              let last = calendar.date(fromDayKey: entry.lastDay)
        else { return "" }
        return "\(calendar.dayText(first)) – \(calendar.dayText(last))"
    }
}

#Preview {
    let esmark = TastSelvWorkplace(id: UUID(), name: "Esmark", address: "Industrivej 10, 8660 Skanderborg")
    let wolt = TastSelvWorkplace(id: UUID(), name: "Wolt", address: "Aarhus centrum")
    let route = TastSelvRoute(
        homeID: UUID(),
        homeAddress: "Søndergade 1, 8000 Aarhus C",
        workplaces: [esmark, wolt],
        kmPerDay: nil
    )
    List {
        EntryCard(entry: TastSelvEntry(route: route, dayKeys: ["2026-10-30", "2026-11-09"], bridgeDays: [.storebaelt: 2]))
    }
}
