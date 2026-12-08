Ops = File.read('input').split(' ').map { |i|
  case i
  when /^\[(\d)\]\z/ then -> a, n { (n.digits.reverse << a).join.to_i }.curry[$1]
  when /^\[\*(\d)\]\z/ then -> a, n { n * a }.curry[$1.to_i]
  when /^\[\/(\d)\]\z/ then -> a, n { n / a }.curry[$1.to_i]
  when /^\[(\d)->(\d)\]\z/ then -> a, b, n { n.to_s.tr(a, b).to_i }.curry[$1, $2]
  when '[oct]' then -> n { n.to_s(8).to_i }
  when '[bksp]' then -> n { n.digits.reverse[0...-1].join.to_i }
  end
}

p (1..3).map { |i|
  Ops.repeated_permutation(i).map { |c|
    c.reduce(0) { |memo, op| op[memo] }
  }
}.flatten.uniq.sum

T, E = Set[0], Set.new
while !T.empty?
  e = T.first
  T.merge Ops.map { |op| r = op[e] }.reject { |r| E.include?(r) || r.digits.size > 4 }
  T.delete(e)
  E.add(e)
end
p E.sum
