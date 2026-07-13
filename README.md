📅 Date Difference Calculator – Multi‑Language Edition

A versatile **date difference calculator** that computes the exact time between two dates: years, months, days, hours, minutes, seconds, and weeks.  
Supports multiple input formats, timezone conversion, working days calculation, and human‑readable output.  
Built in **7 programming languages** – perfect for project planning, age calculation, or learning date/time handling.

## ✨ Features
- **Multiple date formats** – `YYYY-MM-DD`, `DD/MM/YYYY`, `MM/DD/YYYY`, `DD.MM.YYYY`.
- **Time support** – include hours, minutes, and seconds (optional).
- **Timezone handling** – convert both dates to UTC for accurate comparison.
- **Working days** – count only weekdays (Monday–Friday) between dates.
- **Human‑readable output** – e.g., `2 years, 3 months, 5 days, 4 hours`.
- **Command‑line mode** – pass dates as arguments for scripting.
- **Interactive mode** – step‑by‑step prompts with input validation.

## 🗂 Languages & Files
| Language          | File               |
|-------------------|--------------------|
| Python            | `date_diff.py`     |
| Go                | `date_diff.go`     |
| JavaScript (Node) | `date_diff.js`     |
| C#                | `DateDiff.cs`      |
| Java              | `DateDiff.java`    |
| Ruby              | `date_diff.rb`     |
| Swift             | `date_diff.swift`  |

## 🚀 How to Run
Each file is standalone – run it with the appropriate interpreter/compiler.

| Language | Command (interactive) | Command (CLI) |
|----------|----------------------|---------------|
| Python   | `python date_diff.py` | `python date_diff.py 2024-01-01 2024-12-31` |
| Go       | `go run date_diff.go` | `go run date_diff.go 2024-01-01 2024-12-31` |
| JavaScript | `node date_diff.js` | `node date_diff.js 2024-01-01 2024-12-31` |
| C#       | `dotnet run` | `dotnet run -- 2024-01-01 2024-12-31` |
| Java     | `java DateDiff` | `java DateDiff 2024-01-01 2024-12-31` |
| Ruby     | `ruby date_diff.rb` | `ruby date_diff.rb 2024-01-01 2024-12-31` |
| Swift    | `swift date_diff.swift` | `swift date_diff.swift 2024-01-01 2024-12-31` |

## 📊 Example Session (Interactive)
=== Date Difference Calculator ===
Enter first date (YYYY-MM-DD): 2024-01-01
Enter second date (YYYY-MM-DD): 2024-12-31
Include time? (y/n): n

Results:
Years: 0
Months: 11
Days: 365
Weeks: 52
Hours: 8760
Minutes: 525600
Seconds: 31536000
Working days: 261

Human‑readable: 11 months, 30 days

text

## 🔧 Command‑Line Options (Common)
| Option | Description |
|--------|-------------|
| `date1 date2` | Two dates in YYYY-MM-DD format |
| `--format` | Specify input format (default: `%Y-%m-%d`) |
| `--time` | Include time (HH:MM:SS) |
| `--working` | Count only working days (Mon‑Fri) |
| `--human` | Show human‑readable output only |

## 📁 Supported Date Formats
- `YYYY-MM-DD` (default)
- `DD/MM/YYYY`
- `MM/DD/YYYY`
- `DD.MM.YYYY`
- With time: `YYYY-MM-DD HH:MM:SS`

## 🤝 Contributing
Add support for more calendars (Julian, Hijri) or time zones – PRs welcome!

## 📜 License
MIT – use freely.
