//
//  UndoMessage.swift
//  KmKroner
//

import SwiftUI

/// "Logged Esmark" with an Undo button, and a close button if `onClose` is set.
struct UndoMessage: View {
    let text: LocalizedStringKey
    var undoTitle: LocalizedStringKey = "Undo"
    let onUndo: () -> Void
    var onClose: (() -> Void)?

    var body: some View {
        HStack {
            Text(text)
            Spacer()
            Button(action: onUndo) {
                Text(undoTitle)
                    .bold()
                    .frame(minHeight: 44)
                    .contentShape(.rect)
            }
            if let onClose {
                Button(action: onClose) {
                    Label("Close", systemImage: "xmark")
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                        .contentShape(.rect)
                }
                .foregroundStyle(.secondary)
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
        .background(.regularMaterial, in: .rect(cornerRadius: 16))
        .padding()
    }
}

#Preview {
    UndoMessage(text: "Logged Esmark", onUndo: {})
    UndoMessage(text: "87 days added", undoTitle: "Undo all", onUndo: {}, onClose: {})
}
