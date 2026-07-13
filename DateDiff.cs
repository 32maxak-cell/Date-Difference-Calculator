// DateDiff.cs
using System;
using System.Collections.Generic;
using System.Globalization;
using System.Text.RegularExpressions;

class DateDiff
{
    private readonly string[] formats = { "yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "dd.MM.yyyy" };

    public DateTime? ParseDate(string dateStr, bool withTime = false)
    {
        dateStr = dateStr.Trim();
        if (withTime && dateStr.Contains(" "))
        {
            var parts = dateStr.Split(' ');
            if (parts.Length == 2)
            {
                var d = ParseDate(parts[0], false);
                if (d.HasValue)
                {
                    var timeParts = parts[1].Split(':');
                    if (timeParts.Length >= 2)
                    {
                        int h = int.Parse(timeParts[0]);
                        int m = int.Parse(timeParts[1]);
                        int s = timeParts.Length >= 3 ? int.Parse(timeParts[2]) : 0;
                        return d.Value.Date.AddHours(h).AddMinutes(m).AddSeconds(s);
                    }
                }
            }
        }
        foreach (var fmt in formats)
        {
            if (DateTime.TryParseExact(dateStr, fmt, CultureInfo.InvariantCulture, DateTimeStyles.None, out DateTime result))
                return result;
        }
        if (DateTime.TryParse(dateStr, out DateTime fallback))
            return fallback;
        return null;
    }

    public (int years, int months, int days, int totalDays, double totalWeeks, int totalHours, int totalMinutes, int totalSeconds)
        CalculateDiff(DateTime d1, DateTime d2)
    {
        if (d1 > d2) (d1, d2) = (d2, d1);
        var span = d2 - d1;
        int years = d2.Year - d1.Year;
        int months = d2.Month - d1.Month;
        int days = d2.Day - d1.Day;
        if (days < 0) { months--; days += DateTime.DaysInMonth(d2.Year, d2.Month == 1 ? 12 : d2.Month - 1); }
        if (months < 0) { years--; months += 12; }
        return (
            years, months, days,
            (int)span.TotalDays,
            span.TotalDays / 7.0,
            (int)span.TotalHours,
            (int)span.TotalMinutes,
            (int)span.TotalSeconds
        );
    }

    public int WorkingDays(DateTime d1, DateTime d2)
    {
        if (d1 > d2) (d1, d2) = (d2, d1);
        int days = 0;
        for (var d = d1; d <= d2; d = d.AddDays(1))
            if (d.DayOfWeek != DayOfWeek.Saturday && d.DayOfWeek != DayOfWeek.Sunday)
                days++;
        return days;
    }

    public string HumanReadable(int years, int months, int days)
    {
        var parts = new List<string>();
        if (years > 0) parts.Add($"{years} year{(years > 1 ? "s" : "")}");
        if (months > 0) parts.Add($"{months} month{(months > 1 ? "s" : "")}");
        if (days > 0) parts.Add($"{days} day{(days > 1 ? "s" : "")}");
        return parts.Count > 0 ? string.Join(", ", parts) : "Same day";
    }

    static void Main(string[] args)
    {
        var calc = new DateDiff();
        if (args.Length >= 2)
        {
            // CLI mode
            bool withTime = false, working = false, human = false;
            string d1Str = args[0], d2Str = args[1];
            foreach (var arg in args)
            {
                if (arg == "--time") withTime = true;
                if (arg == "--working") working = true;
                if (arg == "--human") human = true;
            }
            var d1 = calc.ParseDate(d1Str, withTime);
            var d2 = calc.ParseDate(d2Str, withTime);
            if (!d1.HasValue || !d2.HasValue)
            {
                Console.WriteLine("Invalid date format.");
                return;
            }
            var diff = calc.CalculateDiff(d1.Value, d2.Value);
            if (human)
            {
                Console.WriteLine(calc.HumanReadable(diff.years, diff.months, diff.days));
            }
            else
            {
                Console.WriteLine($"Years: {diff.years}");
                Console.WriteLine($"Months: {diff.months}");
                Console.WriteLine($"Days: {diff.totalDays}");
                if (working)
                {
                    Console.WriteLine($"Working days: {calc.WorkingDays(d1.Value, d2.Value)}");
                }
                else
                {
                    Console.WriteLine($"Hours: {diff.totalHours}");
                    Console.WriteLine($"Minutes: {diff.totalMinutes}");
                    Console.WriteLine($"Seconds: {diff.totalSeconds}");
                }
            }
            return;
        }

        // Interactive mode
        Console.WriteLine("=== Date Difference Calculator ===");
        Console.WriteLine("Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY");
        Console.Write("Enter first date: ");
        string date1 = Console.ReadLine();
        var dt1 = calc.ParseDate(date1);
        while (!dt1.HasValue)
        {
            Console.Write("Invalid date. Enter first date: ");
            date1 = Console.ReadLine();
            dt1 = calc.ParseDate(date1);
        }
        Console.Write("Enter second date: ");
        string date2 = Console.ReadLine();
        var dt2 = calc.ParseDate(date2);
        while (!dt2.HasValue)
        {
            Console.Write("Invalid date. Enter second date: ");
            date2 = Console.ReadLine();
            dt2 = calc.ParseDate(date2);
        }
        Console.Write("Include time? (y/n): ");
        if (Console.ReadLine()?.ToLower() == "y")
        {
            Console.Write("Enter time for first date (HH:MM:SS, optional): ");
            string time = Console.ReadLine();
            if (!string.IsNullOrEmpty(time))
            {
                var parsed = calc.ParseDate(date1 + " " + time, true);
                if (parsed.HasValue) dt1 = parsed;
            }
            Console.Write("Enter time for second date (HH:MM:SS, optional): ");
            time = Console.ReadLine();
            if (!string.IsNullOrEmpty(time))
            {
                var parsed = calc.ParseDate(date2 + " " + time, true);
                if (parsed.HasValue) dt2 = parsed;
            }
        }
        var diffResult = calc.CalculateDiff(dt1.Value, dt2.Value);
        Console.WriteLine("\nResults:");
        Console.WriteLine($"  Years: {diffResult.years}");
        Console.WriteLine($"  Months: {diffResult.months}");
        Console.WriteLine($"  Days: {diffResult.totalDays}");
        Console.WriteLine($"  Weeks: {diffResult.totalWeeks:F1}");
        Console.WriteLine($"  Hours: {diffResult.totalHours}");
        Console.WriteLine($"  Minutes: {diffResult.totalMinutes}");
        Console.WriteLine($"  Seconds: {diffResult.totalSeconds}");
        Console.WriteLine($"  Working days: {calc.WorkingDays(dt1.Value, dt2.Value)}");
        Console.WriteLine($"\nHuman-readable: {calc.HumanReadable(diffResult.years, diffResult.months, diffResult.days)}");
    }
}
