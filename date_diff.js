// date_diff.js
const readline = require('readline');
const moment = require('moment');

const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
});

class DateDiff {
    parseDate(dateStr, withTime = false) {
        dateStr = dateStr.trim();
        const formats = ['YYYY-MM-DD', 'DD/MM/YYYY', 'MM/DD/YYYY', 'DD.MM.YYYY'];
        if (withTime && dateStr.includes(' ')) {
            const parts = dateStr.split(' ');
            if (parts.length === 2) {
                const d = this.parseDate(parts[0], false);
                if (d && d.isValid()) {
                    const timeParts = parts[1].split(':');
                    if (timeParts.length >= 2) {
                        const h = parseInt(timeParts[0]) || 0;
                        const m = parseInt(timeParts[1]) || 0;
                        const s = parseInt(timeParts[2]) || 0;
                        return d.hour(h).minute(m).second(s);
                    }
                }
            }
        }
        for (const fmt of formats) {
            const m = moment(dateStr, fmt, true);
            if (m.isValid()) return m;
        }
        return null;
    }

    calculateDiff(m1, m2) {
        if (m1.isAfter(m2)) [m1, m2] = [m2, m1];
        const diff = moment.duration(m2.diff(m1));
        const totalDays = Math.floor(diff.asDays());
        const totalHours = Math.floor(diff.asHours());
        const totalMinutes = Math.floor(diff.asMinutes());
        const totalSeconds = Math.floor(diff.asSeconds());
        const years = m2.year() - m1.year();
        let months = m2.month() - m1.month();
        let days = m2.date() - m1.date();
        if (days < 0) {
            months--;
            const prevMonth = m2.clone().subtract(1, 'month');
            days += prevMonth.daysInMonth();
        }
        if (months < 0) {
            years--;
            months += 12;
        }
        return {
            years,
            months,
            days,
            totalDays,
            totalWeeks: totalDays / 7,
            totalHours,
            totalMinutes,
            totalSeconds
        };
    }

    workingDays(m1, m2) {
        if (m1.isAfter(m2)) [m1, m2] = [m2, m1];
        let days = 0;
        const current = m1.clone();
        while (current.isSameOrBefore(m2)) {
            const wd = current.day();
            if (wd !== 0 && wd !== 6) days++;
            current.add(1, 'day');
        }
        return days;
    }

    humanReadable(diff) {
        const parts = [];
        if (diff.years > 0) parts.push(`${diff.years} year${diff.years > 1 ? 's' : ''}`);
        if (diff.months > 0) parts.push(`${diff.months} month${diff.months > 1 ? 's' : ''}`);
        if (diff.days > 0) parts.push(`${diff.days} day${diff.days > 1 ? 's' : ''}`);
        return parts.length ? parts.join(', ') : 'Same day';
    }
}

function ask(question) {
    return new Promise(resolve => rl.question(question, resolve));
}

async function interactive() {
    const calc = new DateDiff();
    console.log('=== Date Difference Calculator ===');
    console.log('Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY');
    let date1 = await ask('Enter first date: ');
    let d1 = calc.parseDate(date1);
    while (!d1) {
        console.log('Invalid date.');
        date1 = await ask('Enter first date: ');
        d1 = calc.parseDate(date1);
    }
    let date2 = await ask('Enter second date: ');
    let d2 = calc.parseDate(date2);
    while (!d2) {
        console.log('Invalid date.');
        date2 = await ask('Enter second date: ');
        d2 = calc.parseDate(date2);
    }
    const includeTime = (await ask('Include time? (y/n): ')).toLowerCase() === 'y';
    if (includeTime) {
        let time = await ask('Enter time for first date (HH:MM:SS, optional): ');
        if (time.trim()) {
            const parsed = calc.parseDate(date1 + ' ' + time, true);
            if (parsed) d1 = parsed;
        }
        time = await ask('Enter time for second date (HH:MM:SS, optional): ');
        if (time.trim()) {
            const parsed = calc.parseDate(date2 + ' ' + time, true);
            if (parsed) d2 = parsed;
        }
    }
    const diff = calc.calculateDiff(d1, d2);
    console.log('\nResults:');
    console.log(`  Years: ${diff.years}`);
    console.log(`  Months: ${diff.months}`);
    console.log(`  Days: ${diff.totalDays}`);
    console.log(`  Weeks: ${diff.totalWeeks.toFixed(1)}`);
    console.log(`  Hours: ${diff.totalHours}`);
    console.log(`  Minutes: ${diff.totalMinutes}`);
    console.log(`  Seconds: ${diff.totalSeconds}`);
    console.log(`  Working days: ${calc.workingDays(d1, d2)}`);
    console.log(`\nHuman-readable: ${calc.humanReadable(diff)}`);
    rl.close();
}

function cli() {
    const args = require('minimist')(process.argv.slice(2));
    const calc = new DateDiff();
    if (!args._ || args._.length < 2) {
        console.log('Usage: node date_diff.js date1 date2 [--format] [--time] [--working] [--human]');
        process.exit(1);
    }
    const d1 = calc.parseDate(args._[0], args.time);
    const d2 = calc.parseDate(args._[1], args.time);
    if (!d1 || !d2) {
        console.log('Invalid date format.');
        process.exit(1);
    }
    const diff = calc.calculateDiff(d1, d2);
    if (args.human) {
        console.log(calc.humanReadable(diff));
    } else {
        console.log(`Years: ${diff.years}`);
        console.log(`Months: ${diff.months}`);
        console.log(`Days: ${diff.totalDays}`);
        if (args.working) {
            console.log(`Working days: ${calc.workingDays(d1, d2)}`);
        } else {
            console.log(`Hours: ${diff.totalHours}`);
            console.log(`Minutes: ${diff.totalMinutes}`);
            console.log(`Seconds: ${diff.totalSeconds}`);
        }
    }
}

if (process.argv.length > 2 && (process.argv[2] !== '-h' && process.argv[2] !== '--help')) {
    cli();
} else {
    interactive();
}
