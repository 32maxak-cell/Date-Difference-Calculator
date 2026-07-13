// date_diff.swift
import Foundation

class DateDiff {
    let formats = ["yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "dd.MM.yyyy"]

    func parseDate(_ dateStr: String, withTime: Bool = false) -> Date? {
        let trimmed = dateStr.trimmingCharacters(in: .whitespacesAndNewlines)
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        if withTime && trimmed.contains(" ") {
            let parts = trimmed.split(separator: " ")
            if parts.count == 2 {
                if let d = parseDate(String(parts[0]), withTime: false) {
                    let timeParts = parts[1].split(separator: ":")
                    if timeParts.count >= 2 {
                        let h = Int(timeParts[0]) ?? 0
                        let m = Int(timeParts[1]) ?? 0
                        let s = timeParts.count >= 3 ? Int(timeParts[2]) ?? 0 : 0
                        return Calendar.current.date(bySettingHour: h, minute: m, second: s, of: d)
                    }
                }
            }
        }
        for fmt in formats {
            formatter.dateFormat = fmt
            if let d = formatter.date(from: trimmed) {
                return d
            }
        }
        return nil
    }

    func calculateDiff(_ d1: Date, _ d2: Date) -> (years: Int, months: Int, days: Int, totalDays: Int, totalWeeks: Double, totalHours: Int, totalMinutes: Int, totalSeconds: Int) {
        let (start, end) = d1 < d2 ? (d1, d2) : (d2, d1)
        let calendar = Calendar.current
        let components = calendar.dateComponents([.year, .month, .day], from: start, to: end)
        let totalSeconds = Int(end.timeIntervalSince(start))
        let totalDays = totalSeconds / 86400
        let totalHours = totalSeconds / 3600
        let totalMinutes = totalSeconds / 60
        var years = components.year ?? 0
        var months = components.month ?? 0
        var days = components.day ?? 0
        if days < 0 {
            months -= 1
            let prevMonth = calendar.date(byAdding: .month, value: -1, to: end)!
            days += calendar.range(of: .day, in: .month, for: prevMonth)?.count ?? 30
        }
        if months < 0 {
            years -= 1
            months += 12
        }
        return (years, months, days, totalDays, Double(totalDays) / 7.0, totalHours, totalMinutes, totalSeconds)
    }

    func workingDays(_ d1: Date, _ d2: Date) -> Int {
        let (start, end) = d1 < d2 ? (d1, d2) : (d2, d1)
        let calendar = Calendar.current
        var days = 0
        var current = start
        while current <= end {
            let weekday = calendar.component(.weekday, from: current)
            if weekday != 1 && weekday != 7 { // 1=Sunday, 7=Saturday
                days += 1
            }
            current = calendar.date(byAdding: .day, value: 1, to: current)!
        }
        return days
    }

    func humanReadable(_ years: Int, _ months: Int, _ days: Int) -> String {
        var parts: [String] = []
        if years > 0 { parts.append("\(years) year\(years > 1 ? "s" : "")") }
        if months > 0 { parts.append("\(months) month\(months > 1 ? "s" : "")") }
        if days > 0 { parts.append("\(days) day\(days > 1 ? "s" : "")") }
        return parts.isEmpty ? "Same day" : parts.joined(separator: ", ")
    }
}

func interactive() {
    let calc = DateDiff()
    print("=== Date Difference Calculator ===")
    print("Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY")
    print("Enter first date: ", terminator: "")
    var date1 = readLine() ?? ""
    var d1 = calc.parseDate(date1)
    while d1 == nil {
        print("Invalid date. Enter first date: ", terminator: "")
        date1 = readLine() ?? ""
        d1 = calc.parseDate(date1)
    }
    print("Enter second date: ", terminator: "")
    var date2 = readLine() ?? ""
    var d2 = calc.parseDate(date2)
    while d2 == nil {
        print("Invalid date. Enter second date: ", terminator: "")
        date2 = readLine() ?? ""
        d2 = calc.parseDate(date2)
    }
    print("Include time? (y/n): ", terminator: "")
    if let include = readLine()?.lowercased(), include == "y" {
        print("Enter time for first date (HH:MM:SS, optional): ", terminator: "")
        if let time = readLine(), !time.isEmpty {
            if let parsed = calc.parseDate(date1 + " " + time, withTime: true) {
                d1 = parsed
            }
        }
        print("Enter time for second date (HH:MM:SS, optional): ", terminator: "")
        if let time = readLine(), !time.isEmpty {
            if let parsed = calc.parseDate(date2 + " " + time, withTime: true) {
                d2 = parsed
            }
        }
    }
    let diff = calc.calculateDiff(d1!, d2!)
    print("\nResults:")
    print("  Years: \(diff.years)")
    print("  Months: \(diff.months)")
    print("  Days: \(diff.totalDays)")
    print("  Weeks: \(String(format: "%.1f", diff.totalWeeks))")
    print("  Hours: \(diff.totalHours)")
    print("  Minutes: \(diff.totalMinutes)")
    print("  Seconds: \(diff.totalSeconds)")
    print("  Working days: \(calc.workingDays(d1!, d2!))")
    print("\nHuman-readable: \(calc.humanReadable(diff.years, diff.months, diff.days))")
}

func cli() {
    let args = CommandLine.arguments.dropFirst()
    var d1Str: String? = nil
    var d2Str: String? = nil
    var withTime = false, working = false, human = false
    var i = 0
    let argArray = Array(args)
    while i < argArray.count {
        let arg = argArray[i]
        if arg == "--time" { withTime = true; i += 1 }
        else if arg == "--working" { working = true; i += 1 }
        else if arg == "--human" { human = true; i += 1 }
        else if d1Str == nil { d1Str = arg; i += 1 }
        else if d2Str == nil { d2Str = arg; i += 1 }
        else { i += 1 }
    }
    guard let d1s = d1Str, let d2s = d2Str else {
        print("Usage: swift date_diff.swift date1 date2 [--time] [--working] [--human]")
        return
    }
    let calc = DateDiff()
    guard let d1 = calc.parseDate(d1s, withTime: withTime) else {
        print("Invalid first date.")
        return
    }
    guard let d2 = calc.parseDate(d2s, withTime: withTime) else {
        print("Invalid second date.")
        return
    }
    let diff = calc.calculateDiff(d1, d2)
    if human {
        print(calc.humanReadable(diff.years, diff.months, diff.days))
    } else {
        print("Years: \(diff.years)")
        print("Months: \(diff.months)")
        print("Days: \(diff.totalDays)")
        if working {
            print("Working days: \(calc.workingDays(d1, d2))")
        } else {
            print("Hours: \(diff.totalHours)")
            print("Minutes: \(diff.totalMinutes)")
            print("Seconds: \(diff.totalSeconds)")
        }
    }
}

if CommandLine.arguments.count > 1 {
    cli()
} else {
    interactive()
}
