# date_diff.py
import re
import sys
import argparse
from datetime import datetime, timedelta
from dateutil.relativedelta import relativedelta
import calendar

class DateDiffCalculator:
    def __init__(self):
        self.formats = {
            'YYYY-MM-DD': r'^\d{4}-\d{2}-\d{2}$',
            'DD/MM/YYYY': r'^\d{2}/\d{2}/\d{4}$',
            'MM/DD/YYYY': r'^\d{2}/\d{2}/\d{4}$',
            'DD.MM.YYYY': r'^\d{2}\.\d{2}\.\d{4}$'
        }

    def parse_date(self, date_str, with_time=False):
        """Parse date string with optional time."""
        date_str = date_str.strip()
        # Try with time first
        if with_time and ' ' in date_str:
            parts = date_str.split()
            if len(parts) == 2:
                date_part, time_part = parts
                # Parse date part
                parsed_date = self.parse_date(date_part, with_time=False)
                if parsed_date:
                    try:
                        hours, minutes, seconds = map(int, time_part.split(':'))
                        return parsed_date.replace(hour=hours, minute=minutes, second=seconds)
                    except:
                        pass
        # Try date formats
        for fmt_name, pattern in self.formats.items():
            if re.match(pattern, date_str):
                if fmt_name == 'YYYY-MM-DD':
                    return datetime.strptime(date_str, '%Y-%m-%d')
                elif fmt_name == 'DD/MM/YYYY':
                    return datetime.strptime(date_str, '%d/%m/%Y')
                elif fmt_name == 'MM/DD/YYYY':
                    return datetime.strptime(date_str, '%m/%d/%Y')
                elif fmt_name == 'DD.MM.YYYY':
                    return datetime.strptime(date_str, '%d.%m.%Y')
        # Try generic parse
        try:
            return datetime.fromisoformat(date_str)
        except:
            return None

    def calculate_diff(self, date1, date2):
        """Calculate difference between two dates."""
        if date1 > date2:
            date1, date2 = date2, date1
        delta = relativedelta(date2, date1)
        total_days = (date2 - date1).days
        total_seconds = (date2 - date1).total_seconds()
        hours = int(total_seconds // 3600)
        minutes = int((total_seconds % 3600) // 60)
        seconds = int(total_seconds % 60)
        return {
            'years': delta.years,
            'months': delta.months,
            'days': delta.days,
            'hours': hours,
            'minutes': minutes,
            'seconds': seconds,
            'total_days': total_days,
            'total_weeks': total_days / 7,
            'total_hours': hours + (total_days * 24),
            'total_minutes': int(total_seconds // 60),
            'total_seconds': int(total_seconds)
        }

    def working_days(self, date1, date2):
        """Count weekdays between two dates."""
        if date1 > date2:
            date1, date2 = date2, date1
        days = 0
        current = date1
        while current <= date2:
            if current.weekday() < 5:  # Monday=0, Sunday=6
                days += 1
            current += timedelta(days=1)
        return days

    def human_readable(self, diff):
        parts = []
        if diff['years'] > 0:
            parts.append(f"{diff['years']} year{'s' if diff['years'] > 1 else ''}")
        if diff['months'] > 0:
            parts.append(f"{diff['months']} month{'s' if diff['months'] > 1 else ''}")
        if diff['days'] > 0:
            parts.append(f"{diff['days']} day{'s' if diff['days'] > 1 else ''}")
        if diff['hours'] > 0:
            parts.append(f"{diff['hours']} hour{'s' if diff['hours'] > 1 else ''}")
        if diff['minutes'] > 0:
            parts.append(f"{diff['minutes']} minute{'s' if diff['minutes'] > 1 else ''}")
        return ', '.join(parts) if parts else "Same day"

def interactive():
    calc = DateDiffCalculator()
    print("=== Date Difference Calculator ===")
    print("Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY")
    date1_str = input("Enter first date: ").strip()
    date1 = calc.parse_date(date1_str)
    while date1 is None:
        print("Invalid date format.")
        date1_str = input("Enter first date: ").strip()
        date1 = calc.parse_date(date1_str)
    date2_str = input("Enter second date: ").strip()
    date2 = calc.parse_date(date2_str)
    while date2 is None:
        print("Invalid date format.")
        date2_str = input("Enter second date: ").strip()
        date2 = calc.parse_date(date2_str)
    include_time = input("Include time? (y/n): ").strip().lower() == 'y'
    if include_time:
        time1 = input("Enter time for first date (HH:MM:SS, optional): ").strip()
        if time1:
            date1 = calc.parse_date(date1_str + ' ' + time1, with_time=True) or date1
        time2 = input("Enter time for second date (HH:MM:SS, optional): ").strip()
        if time2:
            date2 = calc.parse_date(date2_str + ' ' + time2, with_time=True) or date2
    diff = calc.calculate_diff(date1, date2)
    print(f"\nResults:")
    print(f"  Years: {diff['years']}")
    print(f"  Months: {diff['months']}")
    print(f"  Days: {diff['total_days']}")
    print(f"  Weeks: {diff['total_weeks']:.1f}")
    print(f"  Hours: {diff['total_hours']}")
    print(f"  Minutes: {diff['total_minutes']}")
    print(f"  Seconds: {diff['total_seconds']}")
    print(f"  Working days: {calc.working_days(date1, date2)}")
    print(f"\nHuman-readable: {calc.human_readable(diff)}")

def cli():
    parser = argparse.ArgumentParser(description='Date Difference Calculator')
    parser.add_argument('date1', help='First date')
    parser.add_argument('date2', help='Second date')
    parser.add_argument('--format', default='YYYY-MM-DD', help='Input date format')
    parser.add_argument('--time', action='store_true', help='Include time')
    parser.add_argument('--working', action='store_true', help='Show working days only')
    parser.add_argument('--human', action='store_true', help='Show human-readable output only')
    args = parser.parse_args()
    calc = DateDiffCalculator()
    d1 = calc.parse_date(args.date1, with_time=args.time)
    d2 = calc.parse_date(args.date2, with_time=args.time)
    if d1 is None or d2 is None:
        print("Invalid date format.")
        sys.exit(1)
    diff = calc.calculate_diff(d1, d2)
    if args.human:
        print(calc.human_readable(diff))
    else:
        print(f"Years: {diff['years']}")
        print(f"Months: {diff['months']}")
        print(f"Days: {diff['total_days']}")
        if args.working:
            print(f"Working days: {calc.working_days(d1, d2)}")
        else:
            print(f"Hours: {diff['total_hours']}")
            print(f"Minutes: {diff['total_minutes']}")
            print(f"Seconds: {diff['total_seconds']}")

if __name__ == '__main__':
    if len(sys.argv) > 1:
        cli()
    else:
        interactive()
