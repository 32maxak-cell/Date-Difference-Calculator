# date_diff.rb
require 'date'
require 'time'
require 'optparse'

class DateDiff
  FORMATS = ['%Y-%m-%d', '%d/%m/%Y', '%m/%d/%Y', '%d.%m.%Y']

  def parse_date(date_str, with_time = false)
    date_str = date_str.strip
    if with_time && date_str.include?(' ')
      parts = date_str.split(' ')
      if parts.size == 2
        d = parse_date(parts[0], false)
        if d
          time_parts = parts[1].split(':')
          if time_parts.size >= 2
            h = time_parts[0].to_i
            m = time_parts[1].to_i
            s = time_parts[2].to_i rescue 0
            return Time.new(d.year, d.month, d.day, h, m, s)
          end
        end
      end
    end
    FORMATS.each do |fmt|
      begin
        return Date.strptime(date_str, fmt).to_time
      rescue ArgumentError
      end
    end
    begin
      return Time.parse(date_str)
    rescue ArgumentError
      return nil
    end
  end

  def calculate_diff(t1, t2)
    if t1 > t2
      t1, t2 = t2, t1
    end
    total_seconds = (t2 - t1).to_i
    total_days = (total_seconds / 86400).to_i
    total_hours = (total_seconds / 3600).to_i
    total_minutes = (total_seconds / 60).to_i
    # Approximate years, months, days
    d1 = t1.to_date
    d2 = t2.to_date
    years = d2.year - d1.year
    months = d2.month - d1.month
    days = d2.day - d1.day
    if days < 0
      months -= 1
      prev_month = d2.prev_month
      days += prev_month.day
    end
    if months < 0
      years -= 1
      months += 12
    end
    {
      years: years,
      months: months,
      days: days,
      total_days: total_days,
      total_weeks: total_days / 7.0,
      total_hours: total_hours,
      total_minutes: total_minutes,
      total_seconds: total_seconds
    }
  end

  def working_days(t1, t2)
    if t1 > t2
      t1, t2 = t2, t1
    end
    days = 0
    current = t1.to_date
    while current <= t2.to_date
      unless current.saturday? || current.sunday?
        days += 1
      end
      current = current.next_day
    end
    days
  end

  def human_readable(diff)
    parts = []
    if diff[:years] > 0
      parts << "#{diff[:years]} year#{diff[:years] > 1 ? 's' : ''}"
    end
    if diff[:months] > 0
      parts << "#{diff[:months]} month#{diff[:months] > 1 ? 's' : ''}"
    end
    if diff[:days] > 0
      parts << "#{diff[:days]} day#{diff[:days] > 1 ? 's' : ''}"
    end
    parts.empty? ? 'Same day' : parts.join(', ')
  end
end

def interactive
  calc = DateDiff.new
  puts "=== Date Difference Calculator ==="
  puts "Supported formats: YYYY-MM-DD, DD/MM/YYYY, MM/DD/YYYY, DD.MM.YYYY"
  print "Enter first date: "
  date1 = gets.chomp
  t1 = calc.parse_date(date1)
  while t1.nil?
    print "Invalid date. Enter first date: "
    date1 = gets.chomp
    t1 = calc.parse_date(date1)
  end
  print "Enter second date: "
  date2 = gets.chomp
  t2 = calc.parse_date(date2)
  while t2.nil?
    print "Invalid date. Enter second date: "
    date2 = gets.chomp
    t2 = calc.parse_date(date2)
  end
  print "Include time? (y/n): "
  if gets.chomp.downcase == 'y'
    print "Enter time for first date (HH:MM:SS, optional): "
    time = gets.chomp
    if !time.empty?
      parsed = calc.parse_date(date1 + ' ' + time, true)
      t1 = parsed if parsed
    end
    print "Enter time for second date (HH:MM:SS, optional): "
    time = gets.chomp
    if !time.empty?
      parsed = calc.parse_date(date2 + ' ' + time, true)
      t2 = parsed if parsed
    end
  end
  diff = calc.calculate_diff(t1, t2)
  puts "\nResults:"
  puts "  Years: #{diff[:years]}"
  puts "  Months: #{diff[:months]}"
  puts "  Days: #{diff[:total_days]}"
  puts "  Weeks: #{diff[:total_weeks].round(1)}"
  puts "  Hours: #{diff[:total_hours]}"
  puts "  Minutes: #{diff[:total_minutes]}"
  puts "  Seconds: #{diff[:total_seconds]}"
  puts "  Working days: #{calc.working_days(t1, t2)}"
  puts "\nHuman-readable: #{calc.human_readable(diff)}"
end

def cli
  options = {}
  OptionParser.new do |opts|
    opts.on('--format FORMAT', 'Date format') { |v| options[:format] = v }
    opts.on('--time', 'Include time') { options[:time] = true }
    opts.on('--working', 'Show working days') { options[:working] = true }
    opts.on('--human', 'Human-readable output') { options[:human] = true }
  end.parse!
  if ARGV.size < 2
    puts "Usage: ruby date_diff.rb date1 date2 [options]"
    return
  end
  calc = DateDiff.new
  t1 = calc.parse_date(ARGV[0], options[:time])
  t2 = calc.parse_date(ARGV[1], options[:time])
  if t1.nil? || t2.nil?
    puts "Invalid date format."
    return
  end
  diff = calc.calculate_diff(t1, t2)
  if options[:human]
    puts calc.human_readable(diff)
  else
    puts "Years: #{diff[:years]}"
    puts "Months: #{diff[:months]}"
    puts "Days: #{diff[:total_days]}"
    if options[:working]
      puts "Working days: #{calc.working_days(t1, t2)}"
    else
      puts "Hours: #{diff[:total_hours]}"
      puts "Minutes: #{diff[:total_minutes]}"
      puts "Seconds: #{diff[:total_seconds]}"
    end
  end
end

if ARGV.empty?
  interactive
else
  cli
end
