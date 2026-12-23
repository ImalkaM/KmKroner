//
//  DayCalendar.swift
//  KmKroner
//

import Foundation

/// The single definition of "a day" for KmKroner.
///
/// A `Date` is an instant, not a day: which day it falls on depends on the
/// calendar and time zone you ask. The deduction is counted per Danish day,
/// so every part of the app should use this type instead of
/// `Calendar.current` (which follows the phone's settings and changes when
/// the user travels).
///
/// It's a struct holding a configured `Calendar`, rather than an extension on
/// `Calendar`, so the rules (Gregorian, Europe/Copenhagen, Monday first) are
/// fixed in one place and can't be skipped by accident.
// nonisolated: the app defaults to MainActor, but this is pure value logic
// that tests and background work must be able to call from any actor.
nonisolated struct DayCalendar: Sendable {
    /// The calendar the whole app uses.
    static let copenhagen = DayCalendar()

    let calendar: Calendar

    /// App code uses `DayCalendar.copenhagen`; the time zone parameter exists
    /// so tests can prove results don't depend on the device's zone.
    init(timeZone: TimeZone = TimeZone(identifier: "Europe/Copenhagen")!) {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        calendar.firstWeekday = Weekday.monday.rawValue
        // Danish (ISO) week numbers: week 1 has at least 4 days in the new year.
        calendar.minimumDaysInFirstWeek = 4
        self.calendar = calendar
    }

    /// Local midnight at the start of the day `date` falls on.
    func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    /// A stable string for the day, e.g. "2026-11-09". Useful for equality
    /// checks and queries ("all trips on this day") without time-of-day noise.
    ///
    /// Built from date components instead of `DateFormatter`, which depends on
    /// locale settings and is relatively expensive to create.
    func dayKey(_ date: Date) -> String {
        let parts = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", parts.year!, parts.month!, parts.day!)
    }

    /// The start of the day for a key like "2026-11-09", or `nil` if the key
    /// isn't a real date ("2026-02-30", "2026-13-01", "hello").
    func date(fromDayKey key: String) -> Date? {
        let fields = key.split(separator: "-", omittingEmptySubsequences: false)
        guard fields.count == 3,
              fields[0].count == 4, fields[1].count == 2, fields[2].count == 2,
              let year = Int(fields[0]), let month = Int(fields[1]), let day = Int(fields[2]),
              let date = calendar.date(from: DateComponents(year: year, month: month, day: day))
        else { return nil }

        // `Calendar` quietly rolls invalid dates over (Feb 30 → Mar 2), so
        // check the result still has the key we were given.
        return dayKey(date) == key ? date : nil
    }

    /// The Danish income year (indkomstår) a date belongs to. It's the
    /// calendar year, but in Copenhagen time: 1 Jan 00:30 in Copenhagen is
    /// still 31 Dec in UTC.
    func incomeYear(of date: Date) -> Int {
        calendar.component(.year, from: date)
    }

    /// Start-of-day dates for every day in `range` (both ends' days included)
    /// that falls on one of `weekdays`.
    ///
    /// Steps with `calendar.date(byAdding: .day, ...)`, never `+ 86_400`
    /// seconds: on daylight-saving days a Danish day is 23 or 25 hours long,
    /// so adding fixed seconds drifts away from midnight and can skip or
    /// repeat a day.
    func days(in range: ClosedRange<Date>, weekdays: Set<Weekday>) -> [Date] {
        guard !weekdays.isEmpty else { return [] }

        let first = startOfDay(range.lowerBound)
        let last = startOfDay(range.upperBound)
        var result: [Date] = []
        var offset = 0
        while let day = calendar.date(byAdding: .day, value: offset, to: first), day <= last {
            if weekdays.contains(weekday(of: day)) {
                result.append(day)
            }
            offset += 1
        }
        return result
    }

    /// The weeks of the month `date` falls in, Monday first.
    func weeks(inMonthOf date: Date) -> [CalendarWeek] {
        let month = monthInterval(of: date)
        var monday = calendar.dateInterval(of: .weekOfYear, for: month.start)!.start
        var weeks: [CalendarWeek] = []
        while monday < month.end {
            var days: [Date?] = []
            for offset in 0..<7 {
                let day = calendar.date(byAdding: .day, value: offset, to: monday)!
                let isInMonth = day >= month.start && day < month.end
                days.append(isInMonth ? day : nil)
            }
            let number = calendar.component(.weekOfYear, from: monday)
            weeks.append(CalendarWeek(number: number, days: days))
            monday = calendar.date(byAdding: .day, value: 7, to: monday)!
        }
        return weeks
    }

    /// From the first day of `date`'s month up to, not including, the next month.
    func monthInterval(of date: Date) -> DateInterval {
        calendar.dateInterval(of: .month, for: date)!
    }

    /// The first day of the month `count` months after `date`'s; negative goes back.
    func month(_ count: Int, from date: Date) -> Date {
        let start = monthInterval(of: date).start
        return calendar.date(byAdding: .month, value: count, to: start)!
    }

    func isSameMonth(_ first: Date, _ second: Date) -> Bool {
        calendar.isDate(first, equalTo: second, toGranularity: .month)
    }

    /// Local midnight at the start of the day before `date`.
    func dayBefore(_ date: Date) -> Date {
        day(-1, from: date)
    }

    /// Local midnight at the start of the day `count` days after `date`; negative goes back.
    func day(_ count: Int, from date: Date) -> Date {
        calendar.date(byAdding: .day, value: count, to: startOfDay(date))!
    }

    /// The day as text for the screen, e.g. "9 Nov 2026", in the phone's language.
    func dayText(_ date: Date) -> String {
        var style = Date.FormatStyle(date: .abbreviated, time: .omitted)
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    /// The day with its weekday, e.g. "Monday 9 November", in the phone's language.
    func fullDayText(_ date: Date) -> String {
        var style = Date.FormatStyle().weekday(.wide).day().month(.wide)
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    /// The month for the screen, e.g. "November 2026", in the phone's language.
    func monthText(_ date: Date) -> String {
        var style = Date.FormatStyle().month(.wide).year()
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    /// The short weekday for the screen, e.g. "Mon", in the phone's language.
    func weekdayText(_ date: Date) -> String {
        var style = Date.FormatStyle().weekday(.abbreviated)
        style.timeZone = calendar.timeZone
        return date.formatted(style)
    }

    /// The day of the month, 1–31.
    func dayNumber(_ date: Date) -> Int {
        calendar.component(.day, from: date)
    }

    /// Whether `date` falls on a day after today. A later time today is not
    /// in the future: trips are logged per day, so today is always loggable.
    ///
    /// `now` is a parameter so tests can pin "today" instead of depending on
    /// the real clock.
    func isFuture(_ date: Date, now: Date = .now) -> Bool {
        startOfDay(date) > startOfDay(now)
    }

    /// The weekday `date` falls on.
    func weekday(of date: Date) -> Weekday {
        Weekday(rawValue: calendar.component(.weekday, from: date))!
    }
}

/// One row of the month view.
nonisolated struct CalendarWeek: Identifiable {
    /// The Danish week number.
    let number: Int
    /// Monday to Sunday; `nil` where the day belongs to another month.
    let days: [Date?]

    var id: Int { number }
}

/// Days of the week, using `Calendar`'s numbering (1 = Sunday … 7 = Saturday)
/// so values convert directly. Named cases avoid off-by-one mistakes with the
/// raw numbers.
nonisolated enum Weekday: Int, CaseIterable, Sendable {
    case sunday = 1, monday, tuesday, wednesday, thursday, friday, saturday

    /// Monday to Friday.
    static let workdays: Set<Weekday> = [.monday, .tuesday, .wednesday, .thursday, .friday]
}
