//
//  DateFormatting.swift
//  126SkillMap
//
//  Created by Mind Sou on 4/11/26.
//

import Foundation

private let appLocale = Locale(identifier: "en_US")

func formattedDate(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMMM yyyy"
    formatter.locale = appLocale
    return formatter.string(from: date)
}

func formattedDateTime(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMM, HH:mm"
    formatter.locale = appLocale
    return formatter.string(from: date)
}

func formattedDay(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "E"
    formatter.locale = appLocale
    return formatter.string(from: date)
}

func formattedDayNumber(_ date: Date) -> String {
    let formatter = DateFormatter()
    formatter.dateFormat = "dd"
    formatter.locale = appLocale
    return formatter.string(from: date)
}

func weekRangeString(for date: Date) -> String {
    let calendar = Calendar.current
    let weekStart = calendar.date(from: calendar.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date))!
    let weekEnd = calendar.date(byAdding: .day, value: 6, to: weekStart)!

    let formatter = DateFormatter()
    formatter.dateFormat = "dd MMM"
    formatter.locale = appLocale
    return "\(formatter.string(from: weekStart)) – \(formatter.string(from: weekEnd))"
}
