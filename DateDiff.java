// DateDiff.java
import java.time.*;
import java.time.format.*;
import java.time.temporal.ChronoUnit;
import java.util.*;

public class DateDiff {
    private static final String[] FORMATS = {"yyyy-MM-dd", "dd/MM/yyyy", "MM/dd/yyyy", "dd.MM.yyyy"};

    public LocalDateTime parseDate(String dateStr, boolean withTime) throws DateTimeParseException {
        dateStr = dateStr.trim();
        if (withTime && dateStr.contains(" ")) {
            String[] parts = dateStr.split(" ");
            if (parts.length == 2) {
                LocalDate d = parseDateOnly(parts[0]);
                if (d != null) {
                    String[] timeParts = parts[1].split(":");
                    if (timeParts.length >= 2) {
                        int h = Integer.parseInt(timeParts[0]);
                        int m = Integer.parseInt(timeParts[1]);
                        int s = timeParts.length >= 3 ? Integer.parseInt(timeParts[2]) : 0;
                        return LocalDateTime.of(d, LocalTime.of(h, m, s));
                    }
                }
            }
        }
        LocalDate d = parseDateOnly(dateStr);
        return d != null ? d.atStartOfDay() : null;
    }

    private LocalDate parseDateOnly(String dateStr) {
        for (String fmt : FORMATS) {
            try {
                DateTimeFormatter formatter = DateTimeFormatter.ofPattern(fmt);
                return LocalDate.parse(dateStr, formatter);
            } catch (DateTimeParseException e) {}
        }
        try {
            return LocalDate.parse(dateStr);
        } catch (DateTimeParseException e) {
            return null;
        }
    }

    public Map<String, Object> calculateDiff(LocalDateTime d1, LocalDateTime d2) {
        if (d1.isAfter(d2)) {
            LocalDateTime temp = d1; d1 = d2; d2 = temp;
        }
        Period period = Period.between(d1.toLocalDate(), d2.toLocalDate());
        long totalDays = ChronoUnit.DAYS.between(d1, d2);
        long totalHours = ChronoUnit.HOURS.between(d1, d2);
        long totalMinutes = ChronoUnit.MINUTES.between(d1, d2);
        long totalSeconds = ChronoUnit.SECONDS.between(d1, d2);
        Map<String, Object> result = new HashMap<>();
        result.put("years", period.getYears());
        result.put("months", period.getMonths());
        result.put("days", period.getDays());
        result.put("totalDays", totalDays);
        result.put("totalWeeks", totalDays / 7.0);
        result.put("totalHours", totalHours);
        result.put("totalMinutes", totalMinutes);
        result.put("totalSeconds", totalSeconds);
        return result;
    }

    public long workingDays(LocalDateTime d1, LocalDateTime d2) {
        if (d1.isAfter(d2)) {
            LocalDateTime temp = d1; d1 = d2; d2 = temp;
        }
        long days = 0;
        LocalDate current = d1.toLocalDate();
        LocalDate end = d2.toLocalDate();
        while (!current.isAfter(end)) {
            if (current.getDayOfWeek() != DayOfWeek.SATURDAY && current.getDayOfWeek() != DayOfWeek.SUNDAY) {
                days++;
            }
            current = current.plusDays(1);
        }
        return days;
    }

    public String humanReadable(Map<String, Object> diff) {
        List<String> parts = new ArrayList<>();
        int years = (int) diff.get("years");
        int months = (int) diff.get("months");
        int days = (int) diff.get("days");
        if (years > 0) parts.add(years + " year" + (years > 1 ? "s" : ""));
        if (months > 0) parts.add(months + " month" + (months > 1 ? "s" : ""));
        if (days > 0) parts.add(days + " day" + (days > 1 ? "s" : ""));
        return parts.isEmpty() ? "Same day" : String.join(", ", parts);
    }

    public static void main(String[] args) throws Exception {
        DateDiff calc = new DateDiff();
        Scanner scanner = new Scanner(System.in);

        if (args.length >= 2) {
            // CLI mode
            boolean withTime = false, working = false, human = false;
            for (String arg : args) {
                if (arg.equals("--time")) withTime = true;
                if (arg.equals("--working")) working = true;
                if (arg.equals("--human")) human = true;
            }
            try {
                LocalDateTime d1 = calc.parseDate(args[0], withTime);
                LocalDateTime d2 = calc.parseDate(args[1], withTime);
                if (d1 == null || d2 == null) {
                    System.out.println("Invalid date format.");
                    return;
                }
                Map<String, Object> diff = calc.calculateDiff(d1, d2);
                if (human) {
                    System.out.println(calc.humanReadable(diff));
                } else {
                    System.out.println("Years: " + diff.get("years"));
                    System.out.println("Months: " + diff.get("months"));
                    System.out.println("Days: " + diff.get("totalDays"));
                    if (working) {
                        System.out.println("Working days: " + calc.workingDays(d1, d2));
                    } else {
                        System.out.println("Hours: " + diff.get("totalHours"));
                        System.out.println("Minutes: " + diff.get("totalMinutes"));
                        System.out.println("Seconds: " + diff.get("totalSeconds"));
                    }
                }
            } catch (DateTimeParseException e) {
                System.out.println("Invalid date format.");
            }
            return;
        }

        // Interactive mode
        System.out.println("=== Date Difference Calculator ===");
        System.out.println("Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY");
        System.out.print("Enter first date: ");
        String date1 = scanner.nextLine().trim();
        LocalDateTime dt1 = calc.parseDate(date1, false);
        while (dt1 == null) {
            System.out.print("Invalid date. Enter first date: ");
            date1 = scanner.nextLine().trim();
            dt1 = calc.parseDate(date1, false);
        }
        System.out.print("Enter second date: ");
        String date2 = scanner.nextLine().trim();
        LocalDateTime dt2 = calc.parseDate(date2, false);
        while (dt2 == null) {
            System.out.print("Invalid date. Enter second date: ");
            date2 = scanner.nextLine().trim();
            dt2 = calc.parseDate(date2, false);
        }
        System.out.print("Include time? (y/n): ");
        if (scanner.nextLine().trim().equalsIgnoreCase("y")) {
            System.out.print("Enter time for first date (HH:MM:SS, optional): ");
            String time = scanner.nextLine().trim();
            if (!time.isEmpty()) {
                LocalDateTime parsed = calc.parseDate(date1 + " " + time, true);
                if (parsed != null) dt1 = parsed;
            }
            System.out.print("Enter time for second date (HH:MM:SS, optional): ");
            time = scanner.nextLine().trim();
            if (!time.isEmpty()) {
                LocalDateTime parsed = calc.parseDate(date2 + " " + time, true);
                if (parsed != null) dt2 = parsed;
            }
        }
        Map<String, Object> diff = calc.calculateDiff(dt1, dt2);
        System.out.println("\nResults:");
        System.out.println("  Years: " + diff.get("years"));
        System.out.println("  Months: " + diff.get("months"));
        System.out.println("  Days: " + diff.get("totalDays"));
        System.out.printf("  Weeks: %.1f\n", diff.get("totalWeeks"));
        System.out.println("  Hours: " + diff.get("totalHours"));
        System.out.println("  Minutes: " + diff.get("totalMinutes"));
        System.out.println("  Seconds: " + diff.get("totalSeconds"));
        System.out.println("  Working days: " + calc.workingDays(dt1, dt2));
        System.out.println("\nHuman-readable: " + calc.humanReadable(diff));
        scanner.close();
    }
}
