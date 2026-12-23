//
//  UndoMessage.swift
//  KmKroner
//

import SwiftUI

/// "Logged Esmark" with an Undo button.
struct UndoMessage: View {
    let workplaceName: String
    let onUndo: () -> Void

    var body: some View {
        HStack {
            Text("Logged \(workplaceName)")
            Spacer()
            Button("Undo", action: onUndo)
                .bold()
        }
        .padding()
        .background(.regularMaterial, in: .rect(cornerRadius: 16))
        .padding()
    }
}

#Preview {
    UndoMessage(workplaceName: "Esmark", onUndo: {})
}
