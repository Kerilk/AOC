F = File.read('input').lines.map(&:chomp).map(&:chars)
H = F.size
p F[0..-1].each_with_index.sum { |l, i|
  l[0..-1].each_with_index.select { |e, _| e == '#' }.sum { |e, j|
    (1..(H - [i,j].max - 1)).count { |k|
      [[i+k, j], [i, j+k], [i+k, j+k]].all? { |x, y| F[x][y] == '#' }
    }
  }
}
