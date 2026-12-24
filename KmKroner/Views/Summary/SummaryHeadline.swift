//
//  SummaryHeadline.swift
//  KmKroner
//

import SwiftUI

/// The days logged in a year, and how many TastSelv entries they make.
struct SummaryHeadline: View {
    let dayCount: Int
    let entryCount: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(dayCount == 1 ? "1 day logged" : "\(dayCount) days logged")
                .font(.title2.bold())
            Text(entryText)
                .foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }

    private var entryText: LocalizedStringKey {
        switch entryCount {
        // Every day was paid by an employer.
        case 0: "No entries for TastSelv"
        case 1: "1 entry for TastSelv"
        default: "\(entryCount) entries for TastSelv"
        }
    }
}

#Preview {
    List {
        SummaryHeadline(dayCount: 32, entryCount: 3)
        SummaryHeadline(dayCount: 1, entryCount: 0)
    }
}
