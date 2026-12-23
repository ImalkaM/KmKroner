//
//  MonthTotals.swift
//  KmKroner
//

import SwiftUI

/// The days driven to each workplace in a month, with the km per day.
struct MonthTotals: View {
    let totals: [WorkplaceTotal]

    var body: some View {
        // A grid, so the days and km line up below each other.
        Grid(alignment: .leadingFirstTextBaseline, horizontalSpacing: 16, verticalSpacing: 12) {
            ForEach(totals) { total in
                GridRow {
                    workplace(total.day)
                    Text(total.dayCount == 1 ? "1 day" : "\(total.dayCount) days")
                        .gridColumnAlignment(.trailing)
                    Text("\(total.day.kmPerDay, format: .number) km/day")
                        .foregroundStyle(.secondary)
                        .gridColumnAlignment(.trailing)
                }
            }
        }
    }

    private func workplace(_ day: WorkplaceDay) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Circle()
                .fill(WorkplaceColor(tag: day.colorTag).color)
                .frame(width: 8, height: 8)
            VStack(alignment: .leading) {
                Text(day.name)
                if day.reimbursed {
                    Text("Paid by employer")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
        }
        // Takes the free space, which pushes the numbers to the right.
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

#Preview {
    let esmark = WorkplaceDay(workplaceID: UUID(), name: "Esmark", colorTag: "blue", kmPerDay: 42.6, reimbursed: false)
    let paid = WorkplaceDay(workplaceID: UUID(), name: "Norlax", colorTag: "teal", kmPerDay: 118, reimbursed: true)
    MonthTotals(totals: [WorkplaceTotal(day: esmark, dayCount: 12), WorkplaceTotal(day: paid, dayCount: 1)])
        .padding()
}
