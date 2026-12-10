require 'matrix'
Dirs = {
 :up    => -1 + 0i,
 :down  =>  1 + 0i,
 :left  =>  0 - 1i,
 :right =>  0 + 1i,
}
Opp = {
  :up    => :down,
  :down  => :up,
  :left  => :right,
  :right => :left,
}
Opens = {
  '#' => Set[],
  '.' => Set[:up,   :down, :left, :right],
  '|' => Set[:up,   :down],
  '-' => Set[:left, :right],
  'F' => Set[:down, :right],
  '7' => Set[:down, :left],
  'L' => Set[:up,   :right],
  'J' => Set[:up,   :left],
}
OpensToSym = Opens.invert
Costs = {
  '#' =>  0,
  '.' =>  0,
  '|' =>  2,
  '-' =>  3,
  'F' =>  5,
  '7' =>  7,
  'L' => 11,
  'J' => 13,
}
PP = {
  '#' => '█',
  '.' => ' ',
  '|' => '│',
  '-' => '─',
  'F' => '┌',
  '7' => '┐',
  'L' => '└',
  'J' => '┘',
}
beautify     = lambda { |char| PP[char] }
print_raw    = lambda { |grid| puts grid.row_vectors.map { |l| l.to_a.join }.join("\n") }
print        = lambda { |grid| puts grid.row_vectors.map { |l| l.to_a.map(&beautify).join }.join("\n") }
cost         = lambda { |grid| grid.each_with_index.sum { |c, i, j| Costs[c] * (1 + i + j*1000) } }
grid_include = lambda { |grid, coords| 0 <= coords.real && coords.real < grid.row_count && 0 <= coords.imag && coords.imag < grid.column_count }
char         = lambda do |grid, position, direction|
   coords = position + Dirs[direction]
   grid_include[grid, coords] ? grid[*coords.rect] : nil
end
can_go       = lambda do |grid, position, direction|
  c = char[grid, position, direction]
  c && Opens[c].include?(Opp[direction])
end
open_set     = lambda { |grid, coords| Dirs.keys.select(&can_go.curry[grid, coords]).to_set }
in_pipes     = lambda do |grid, coords|
  open_set[grid, coords].select do |direction|
    c = char[grid, coords, direction]
    c != '#' && c != '.'
  end.to_set
end

g = Matrix[*File.read('input').lines.map(&:chomp).map(&:chars)]

loop do
  found = false
  (0...g.row_count).each { |i|
    (0...g.column_count).each { |j|
      next if g[i, j] != '.'
      coords = Complex(i, j)
      c = if (p = in_pipes[g, coords]).size == 2
        OpensToSym[p]
      elsif newc = OpensToSym[open_set[g, coords]]
        newc
      else
        nil
      end
      g[i, j], found = c, true if c && c != '.'
    }
  }
  break if !found
end
print[g]
p cost[g]

traverse = lambda do |grid, coords, in_dir|
  s_coords = coords
  while (c = grid[*coords.rect]) != '.'
    out_dir = (Opens[c] - [in_dir]).first
    in_dir = Opp[out_dir]
    coords = coords + Dirs[out_dir]
    raise "Cycle!" if s_coords == coords
  end
  pipes = in_pipes[grid, coords]
  new_dirs = (pipes.size == 2 ? pipes : open_set[grid, coords]).to_a - [in_dir]
  [coords, in_dir, new_dirs]
end

fix_graph = lambda do |g|
  empty = g.each_with_index.find_all { |e, i, j| e == '.' }.size
  start = g.each_with_index.find { |e, i, j| e == '.' && in_pipes[g, Complex(i, j)].size == 1 }
  start_coords = Complex(*start[1..2])
  pipe_dir = in_pipes[g, Complex(start_coords)].first
  to_fix = traverse[g, start_coords + Dirs[pipe_dir], Opp[pipe_dir]]
  path = [to_fix]
  while path.size < empty
    path.size
    if path.last.first == start_coords || path.last.last.empty? # loop || dead end
      p, _, _ = *path.pop
      g[*p.rect] = '.'
      raise "error" if path.empty?
    else # search continuation
      p, in_dir, opens = *path.last
      out_dir = opens.first
      g[*p.rect] = OpensToSym[Set[in_dir, out_dir]]
      opens.delete(out_dir)
      to_fix = traverse[g, p + Dirs[out_dir], Opp[out_dir]]
      path << to_fix
    end
    puts '--------------------------------------------------------------------'
    print[g]
  end
  p, in_dir, opens = *path.last
  g[*p.rect] = OpensToSym[in_pipes[g, p]]
end

fix_graph[g]
print[g]
p cost[g]
