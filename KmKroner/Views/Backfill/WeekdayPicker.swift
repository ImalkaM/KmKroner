//
//  WeekdayPicker.swift
//  KmKroner
//

import SwiftUI

/// Seven buttons, Monday first, to turn weekdays on and off.
struct WeekdayPicker: View {
    @Binding var selection: Set<Weekday>

    private let calendar = DayCalendar.copenhagen

    var body: some View {
        HStack(spacing: 4) {
            // Any full week gives the seven names; a month's second week is always full.
            ForEach(calendar.weeks(inMonthOf: .now)[1].days, id: \.self) { day in
                if let day { button(for: day) }
            }
        }
        // Any larger and the names shrink to different sizes to fit.
        .dynamicTypeSize(...DynamicTypeSize.xxLarge)
    }

    private func button(for day: Date) -> some View {
        let weekday = calendar.weekday(of: day)
        let isOn = selection.contains(weekday)
        return Button {
            if isOn {
                selection.remove(weekday)
            } else {
                selection.insert(weekday)
            }
        } label: {
            Text(calendar.weekdayText(day))
                .font(.subheadline)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, minHeight: 44)
                .foregroundStyle(isOn ? .white : .primary)
                .background(isOn ? Color.accentColor : Color.secondary.opacity(0.15), in: .rect(cornerRadius: 10))
        }
        // Without a style, a tap anywhere in the form row presses all seven.
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
    }
}

#Preview {
    @Previewable @State var selection = Weekday.workdays
    Form {
        WeekdayPicker(selection: $selection)
    }
}
