// date_diff.go
package main

import (
	"bufio"
	"flag"
	"fmt"
	"os"
	"strconv"
	"strings"
	"time"
)

type DateDiff struct{}

func (d *DateDiff) parseDate(dateStr string, withTime bool) (time.Time, bool) {
	dateStr = strings.TrimSpace(dateStr)
	formats := []string{
		"2006-01-02",
		"02/01/2006",
		"01/02/2006",
		"02.01.2006",
	}
	if withTime && strings.Contains(dateStr, " ") {
		parts := strings.Split(dateStr, " ")
		if len(parts) == 2 {
			t, ok := d.parseDate(parts[0], false)
			if ok {
				timeParts := strings.Split(parts[1], ":")
				if len(timeParts) >= 2 {
					h, _ := strconv.Atoi(timeParts[0])
					m, _ := strconv.Atoi(timeParts[1])
					s := 0
					if len(timeParts) >= 3 {
						s, _ = strconv.Atoi(timeParts[2])
					}
					return time.Date(t.Year(), t.Month(), t.Day(), h, m, s, 0, time.UTC), true
				}
			}
		}
	}
	for _, fmt := range formats {
		t, err := time.Parse(fmt, dateStr)
		if err == nil {
			return t, true
		}
	}
	return time.Time{}, false
}

func (d *DateDiff) calculateDiff(t1, t2 time.Time) map[string]interface{} {
	if t1.After(t2) {
		t1, t2 = t2, t1
	}
	diff := t2.Sub(t1)
	totalDays := int(diff.Hours() / 24)
	totalHours := int(diff.Hours())
	totalMinutes := int(diff.Minutes())
	totalSeconds := int(diff.Seconds())
	// Calculate years, months, days (approximate)
	years := t2.Year() - t1.Year()
	months := int(t2.Month()) - int(t1.Month())
	days := t2.Day() - t1.Day()
	if days < 0 {
		months--
		// get days in previous month
		prevMonth := t2.AddDate(0, -1, 0)
		days += prevMonth.Day()
	}
	if months < 0 {
		years--
		months += 12
	}
	return map[string]interface{}{
		"years":         years,
		"months":        months,
		"days":          days,
		"total_days":    totalDays,
		"total_weeks":   float64(totalDays) / 7,
		"total_hours":   totalHours,
		"total_minutes": totalMinutes,
		"total_seconds": totalSeconds,
	}
}

func (d *DateDiff) workingDays(t1, t2 time.Time) int {
	if t1.After(t2) {
		t1, t2 = t2, t1
	}
	days := 0
	for d := t1; !d.After(t2); d = d.AddDate(0, 0, 1) {
		weekday := d.Weekday()
		if weekday != time.Saturday && weekday != time.Sunday {
			days++
		}
	}
	return days
}

func (d *DateDiff) humanReadable(diff map[string]interface{}) string {
	parts := []string{}
	if y := diff["years"].(int); y > 0 {
		parts = append(parts, fmt.Sprintf("%d year%s", y, plural(y)))
	}
	if m := diff["months"].(int); m > 0 {
		parts = append(parts, fmt.Sprintf("%d month%s", m, plural(m)))
	}
	if d := diff["days"].(int); d > 0 {
		parts = append(parts, fmt.Sprintf("%d day%s", d, plural(d)))
	}
	if len(parts) == 0 {
		return "Same day"
	}
	return strings.Join(parts, ", ")
}

func plural(n int) string {
	if n > 1 {
		return "s"
	}
	return ""
}

func interactive() {
	scanner := bufio.NewScanner(os.Stdin)
	calc := &DateDiff{}
	fmt.Println("=== Date Difference Calculator ===")
	fmt.Println("Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY")
	fmt.Print("Enter first date: ")
	scanner.Scan()
	date1Str := scanner.Text()
	t1, ok := calc.parseDate(date1Str, false)
	for !ok {
		fmt.Print("Invalid date. Enter first date: ")
		scanner.Scan()
		date1Str = scanner.Text()
		t1, ok = calc.parseDate(date1Str, false)
	}
	fmt.Print("Enter second date: ")
	scanner.Scan()
	date2Str := scanner.Text()
	t2, ok := calc.parseDate(date2Str, false)
	for !ok {
		fmt.Print("Invalid date. Enter second date: ")
		scanner.Scan()
		date2Str = scanner.Text()
		t2, ok = calc.parseDate(date2Str, false)
	}
	fmt.Print("Include time? (y/n): ")
	scanner.Scan()
	if strings.ToLower(scanner.Text()) == "y" {
		fmt.Print("Enter time for first date (HH:MM:SS, optional): ")
		scanner.Scan()
		timeStr := scanner.Text()
		if timeStr != "" {
			if t, ok := calc.parseDate(date1Str+" "+timeStr, true); ok {
				t1 = t
			}
		}
		fmt.Print("Enter time for second date (HH:MM:SS, optional): ")
		scanner.Scan()
		timeStr = scanner.Text()
		if timeStr != "" {
			if t, ok := calc.parseDate(date2Str+" "+timeStr, true); ok {
				t2 = t
			}
		}
	}
	diff := calc.calculateDiff(t1, t2)
	fmt.Printf("\nResults:\n")
	fmt.Printf("  Years: %d\n", diff["years"])
	fmt.Printf("  Months: %d\n", diff["months"])
	fmt.Printf("  Days: %d\n", diff["total_days"])
	fmt.Printf("  Weeks: %.1f\n", diff["total_weeks"])
	fmt.Printf("  Hours: %d\n", diff["total_hours"])
	fmt.Printf("  Minutes: %d\n", diff["total_minutes"])
	fmt.Printf("  Seconds: %d\n", diff["total_seconds"])
	fmt.Printf("  Working days: %d\n", calc.workingDays(t1, t2))
	fmt.Printf("\nHuman-readable: %s\n", calc.humanReadable(diff))
}

func cli() {
	date1 := flag.String("date1", "", "First date")
	date2 := flag.String("date2", "", "Second date")
	format := flag.String("format", "YYYY-MM-DD", "Date format")
	withTime := flag.Bool("time", false, "Include time")
	working := flag.Bool("working", false, "Show working days only")
	human := flag.Bool("human", false, "Show human-readable output only")
	flag.Parse()
	if *date1 == "" || *date2 == "" {
		fmt.Println("Usage: date_diff -date1 YYYY-MM-DD -date2 YYYY-MM-DD")
		return
	}
	calc := &DateDiff{}
	t1, ok := calc.parseDate(*date1, *withTime)
	if !ok {
		fmt.Println("Invalid first date.")
		return
	}
	t2, ok := calc.parseDate(*date2, *withTime)
	if !ok {
		fmt.Println("Invalid second date.")
		return
	}
	diff := calc.calculateDiff(t1, t2)
	if *human {
		fmt.Println(calc.humanReadable(diff))
	} else {
		fmt.Printf("Years: %d\n", diff["years"])
		fmt.Printf("Months: %d\n", diff["months"])
		fmt.Printf("Days: %d\n", diff["total_days"])
		if *working {
			fmt.Printf("Working days: %d\n", calc.workingDays(t1, t2))
		} else {
			fmt.Printf("Hours: %d\n", diff["total_hours"])
			fmt.Printf("Minutes: %d\n", diff["total_minutes"])
			fmt.Printf("Seconds: %d\n", diff["total_seconds"])
		}
	}
}

func main() {
	if len(os.Args) > 1 && (os.Args[1] == "-date1" || os.Args[1] == "--date1") {
		cli()
	} else {
		interactive()
	}
}
