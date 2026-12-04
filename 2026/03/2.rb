F = File.read('input').lines.map(&:chomp).map(&:chars)
H = F.size
R = 0...H
p F[0..-1].each_with_index.sum { |l, i|
  l[0..-1].each_with_index.select { |e, _| e == '#' }.sum { |e, j|
    (1...(H-i)).sum { |k|
      (0...k).count { |m|
        [[i+m, j+k-m], [i+k-m, j-m], [i+k, j+k-m-m]].all? { |x, y| R.include?(x) && R.include?(y) && F[x][y] == '#' }
      }
    }
  }
}
