require 'matrix'
Edges = File.read('ref').lines.map(&:chomp).map { |l| l.split('-') }.map { |(a,b)| [[a.to_i], b.split(',').map(&:to_i)] }.map { |a, b| a.product(b) + b.product(a) }.flatten(1)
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
p corners = Graph.find_all { |n, e| e.size == 2 }.map(&:first)
coords = corners.map(&method(:diagonal_sweep))
p coords.map { |g| g.find_all { |n, d| d == Size - 1 }.map(&:first) }.reduce(:&).first

coords0 = coords[0]
p adjacent_corner = coords0.find { |n, d| d == Size - 1 && corners.include?(n) }.first
coords1 = coords.find { |c| c[adjacent_corner] == 0 }
p grid = Nodes.map { |n| [n, Vector[coords0[n], coords1[n]]] }.to_h
targets = [[1, Vector[11, 20]], [2, Vector[10, 22]], [3, Vector[12, 20]]]
#targets = [[1, Vector[47, 30]], [2, Vector[29, 59]], [3, Vector[56, 35]]]
translation = targets[0][1] - grid[targets[0][0]]
p scale = (targets[1][1] - targets[0][1]).magnitude / (grid[targets[1][0]] - grid[targets[0][0]]).magnitude
p angle = 
grid.transform_values! { |p| p + translation }
p grid
