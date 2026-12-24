//
//  WentHomeQuestion.swift
//  KmKroner
//

import SwiftUI

/// Asks if the user went home between the day's jobs. TastSelv enters the
/// day as one route if they didn't.
struct WentHomeQuestion: View {
    /// `nil` until answered, so neither button is chosen.
    let answer: Bool?
    let onAnswer: (Bool) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Did you go home in between?")
            Picker("Did you go home in between?", selection: selection) {
                // The tags must have the same type as the selection.
                Text("Yes").tag(Bool?.some(true))
                Text("No").tag(Bool?.some(false))
            }
            .pickerStyle(.segmented)
            .controlSize(.large)
            Text("Answer No if you drove straight from job to job.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }

    private var selection: Binding<Bool?> {
        Binding(
            get: { answer },
            set: { newAnswer in
                if let newAnswer { onAnswer(newAnswer) }
            }
        )
    }
}

#Preview {
    Form {
        WentHomeQuestion(answer: nil) { _ in }
        WentHomeQuestion(answer: false) { _ in }
    }
}
