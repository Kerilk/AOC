l = File.read('input').lines.map(&:to_i).tally.sort_by(&:last).map(&:first)
puts l.last(3).reduce(:*)
puts l.first(3).reduce(:*)
