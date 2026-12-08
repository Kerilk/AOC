require 'matrix'
Edges = File.read('input').lines.map(&:chomp).map { |l| l.split('-') }.
             map { |(a,b)| [[a], b.split(',')] }.
             map { |a, b| a.product(b) + b.product(a) }.
             flatten(1)
Graph = Edges.reduce(Hash.new { |h, k| h[k] = [] }) { |memo, (a, b)| memo[a].push(b); memo }
Nodes = Edges.flatten.to_set
Size = Math.sqrt(Nodes.size).round

def diagonal_sweep(n)
  g = {n=>0}
  q = Set[n]
  while !q.empty?
    q2 = Set.new
    q.each { |a|
      Graph[a].each { |b|
        if !g.include?(b) && !q.include?(b)
          g[b] = g[a] + 1
          q2.add(b)
        end
      }
    }
    q = q2
  end
  g
end
corners = Graph.find_all { |n, e| e.size == 2 }.map(&:first)
coords = corners.map(&method(:diagonal_sweep))
puts coords.map { |g| g.find_all { |n, d| d == Size - 1 }.map(&:first) }.reduce(:&).first

coords0 = coords[0]
adjacent_corner = coords0.find { |n, d| d == Size - 1 && corners.include?(n) }.first
coords1 = coords.find { |c| c[adjacent_corner] == 0 }
# Grid, tilted by 45°, but scaled correctly
g = Nodes.map { |n| [n, Vector[coords0[n], coords1[n]]/Math.sqrt(2)] }.to_h
p1, p2, p3 = Vector[47, 30], Vector[29, 59], Vector[56, 35]

# Are we flipped?
if (Matrix.columns([p2 - p1, p3 - p1]).determinant +
    Matrix.columns([g['2'] - g['1'], g['3'] - g['1']]).determinant).abs < 0.00001
  g.transform_values! { |p| Vector[p[1], p[0]] }
end

u, v = (p2 - p1).normalize, (g['2'] - g['1']).normalize
rotation = Matrix[[v.dot(u), -Matrix.columns([v, u]).determinant],
                  [Matrix.columns([v, u]).determinant, v.dot(u)]]
puts (rotation * (g['2026']-g['1']) + p1).to_a.map(&:round).join(",")
