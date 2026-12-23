//
//  WorkplaceColorPicker.swift
//  KmKroner
//

import SwiftUI

struct WorkplaceColorPicker: View {
    @Binding var selection: WorkplaceColor

    var body: some View {
        HStack {
            ForEach(WorkplaceColor.allCases, id: \.self) { option in
                Button { selection = option } label: {
                    Circle()
                        .fill(option.color)
                        .frame(maxWidth: 32)
                        .overlay {
                            if option == selection {
                                Image(systemName: "checkmark")
                                    .foregroundStyle(.white)
                            }
                        }
                }
                .accessibilityLabel(option.rawValue)
                .accessibilityAddTraits(option == selection ? .isSelected : [])
            }
        }
        // Otherwise one tap in a form row presses every button in it.
        .buttonStyle(.borderless)
    }
}

#Preview {
    @Previewable @State var color = WorkplaceColor.teal
    Form { WorkplaceColorPicker(selection: $color) }
}
