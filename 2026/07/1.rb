require 'matrix'

I = File.read('input').lines.map { |l|
  case l
  when /^([A-Z]+) is at (\d+),(\d+)/ then [$1, [$2.to_i, $3.to_i]]
  when /^([A-Z]+) is ([+-]\d+),([+-]\d+) from ([A-Z]+)/ then [$1, [[$2.to_i, $3.to_i], $4]]
  when /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)/ then [$1, [$2, $3]]
  else raise "unrecognized instruction #{l}"
  end
}

vars = I.reduce(Set.new) { |memo, (name, r)|
  memo.add(name)
  case r
  in [Array, String => n]
    memo.add(n)
  in [String => n1, String => n2]
    memo.add(n1)
    memo.add(n2)
  else
    memo
  end
}.to_a.sort.each_with_index.to_h

mat = I.each_with_index.inject(Matrix.zero(I.size, vars.size + 2)) { |m, ((name, r), i)|
  case r
  in [[x, y], String => n]
    m[i, vars[name]] = 1
    m[i, vars[n]] = -1
    m[i, -2], m[i, -1] = -x, -y
  in [String => n1, String => n2]
    m[i, vars[name]] = 2
    m[i, vars[n1]] = -1
    m[i, vars[n2]] = -1
  in [x, y]
    m[i, vars[name]] = 1
    m[i, -2], m[i, -1] = -x, -y
  end
  m
}

def gauss_jordan(matrix)
  rows = matrix.map(&:to_r).row_vectors

  matrix.row_count.times.inject(0) do |pivot, r|
    break if pivot >= matrix.column_count
    # Starting from row r, find the first non zero entry at collumn
    # pivot, if none, look for adjacent position
    i = r
    while rows[i][pivot] == 0
      i += 1
      if i == matrix.row_count
        i = r
        pivot += 1
        return Matrix[*rows] if pivot == matrix.column_count
      end
    end
    # Pivot to r by swapping and normalizing on the fly
    rows[i], rows[r] = rows[r], rows[i] / rows[i][pivot]
    # Eliminate pivot from all the other rows
    matrix.row_count.times do |idx|
      next if idx == r
      rows[idx] = rows[idx] - rows[idx][pivot] * rows[r]
    end
    pivot += 1
  end

  Matrix[*rows]
end

tr = gauss_jordan(mat)
['SHOVEL', 'X'].each do |e|
  r = catch(:found) do
    I.size.times do |i|
      throw(:found, i) if tr[i, vars[e]].to_i == 1
    end
    nil
  end
  puts tr[r, -2..-1].to_a.map(&:to_i).map(&:abs).join(',')
end
