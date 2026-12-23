//
//  SaveErrorAlert.swift
//  KmKroner
//

import SwiftUI

extension View {
    /// Shows "Couldn’t save the change" while `message` has a text. OK clears it.
    func saveErrorAlert(_ message: Binding<String?>) -> some View {
        alert(
            "Couldn’t save the change",
            isPresented: Binding(
                get: { message.wrappedValue != nil },
                set: { isShowing in
                    if !isShowing { message.wrappedValue = nil }
                }
            ),
            // Keeps the text on screen while the alert fades out.
            presenting: message.wrappedValue
        ) { _ in
            Button("OK") {}
        } message: { text in
            Text(text)
        }
    }
}
