//
//  ExtraTripsInfoView.swift
//  KmKroner
//

import SwiftUI

/// Opens the explanation of when extra trips count.
struct ExtraTripsInfoButton: View {
    @State private var isShowingInfo = false

    var body: some View {
        Button {
            isShowingInfo = true
        } label: {
            Label("When do extra trips count?", systemImage: "info.circle")
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
        }
        // Otherwise a tap anywhere in a Form row presses it.
        .buttonStyle(.borderless)
        .sheet(isPresented: $isShowingInfo) { ExtraTripsInfoView() }
    }
}

/// SKAT's rule for more than one round trip a day, in plain words.
struct ExtraTripsInfoView: View {
    @Environment(\.dismiss) private var dismiss

    // C.A.4.3.3.2.1, "Flere daglige befordringer". Read 23 Dec 2026.
    private let guide = URL(string: "https://info.skat.dk/data.aspx?oid=2061743")!

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Label("A long break between two shifts can be a good reason to drive home.", systemImage: "clock")
                    Label("Driving home for lunch normally doesn’t count if you can eat at work, for example in a canteen.", systemImage: "fork.knife")
                    Label("You may have to show that you made the trips. Your note helps you remember why.", systemImage: "square.and.pencil")
                } footer: {
                    Text("SKAT looks at how long the break was and whether you could eat at work.")
                }
                Section {
                    Link("Read SKAT’s guide (in Danish)", destination: guide)
                }
            }
            .navigationTitle("Extra trips")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

#Preview {
    ExtraTripsInfoView()
}
