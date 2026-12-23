//
//  WorkplaceBadge.swift
//  KmKroner
//

import SwiftUI

/// A coloured dot with the workplace's initials, e.g. "E" for Esmark.
struct WorkplaceBadge: View {
    let name: String
    let colorTag: String

    var body: some View {
        // An unknown colour name falls back to blue instead of failing.
        let workplaceColor = WorkplaceColor(rawValue: colorTag) ?? .blue
        Text(initials)
            .font(.subheadline.bold())
            .foregroundStyle(.white)
            // The circle has a fixed size, so the letters do too.
            .dynamicTypeSize(.large)
            .frame(width: 36, height: 36)
            .background(workplaceColor.color, in: .circle)
            // VoiceOver already reads the name next to it.
            .accessibilityHidden(true)
    }

    /// The first letter of the first two words: "Wolt Courier" gives "WC".
    private var initials: String {
        var letters = ""
        for word in name.split(separator: " ").prefix(2) {
            letters += word.prefix(1).uppercased()
        }
        return letters
    }
}

#Preview {
    VStack {
        ForEach(WorkplaceColor.allCases, id: \.self) { color in
            WorkplaceBadge(name: color.rawValue, colorTag: color.rawValue)
        }
    }
}
