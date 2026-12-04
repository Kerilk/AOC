Bs = File.read('input').lines.map(&:chomp).map(&:chars)
print = lambda { |bs|
  bs.sum { |b|
    (1..b.size).find { |l|
      (b + ['?']*(l-(b.size % l))).each_slice(l).to_a.transpose.map(&:uniq).each { |p| p.delete('?') }.all? { |p| p.size <= 1 }
    }
  }
}
p print[Bs], print[[Bs.flatten]]
