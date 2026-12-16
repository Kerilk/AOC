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
def print_grid(grid)
  puts grid.row_vectors.map { |l| l.to_a.map { |c| PP[c] }.join }.join("\n")
end
def cost(grid)
   grid.each_with_index.sum { |c, i, j| Costs[c] * (1 + i + j*1000) }
end
def grid_include?(grid, coords)
  0 <= coords.real && coords.real < grid.row_count && 0 <= coords.imag && coords.imag < grid.column_count
end
def char(grid, position, direction)
  coords = position + Dirs[direction]
  grid_include?(grid, coords) ? grid[*coords.rect] : nil
end
def empty_halo(grid, position)
  Dirs.keys.select { |dir| char(grid, position, dir) == '.' }.map { |dir| position + Dirs[dir] }
end
def can_go?(grid, position, direction)
  c = char(grid, position, direction)
  c && Opens[c].include?(Opp[direction])
end
def open_set(grid, coords)
  Dirs.keys.select(&method(:can_go?).curry[grid, coords]).to_set
end
def in_pipes(grid, coords)
  open_set(grid, coords).select do |direction|
    c = char(grid, coords, direction)
    c != '#' && c != '.'
  end.to_set
end
def forced_pos(grid, set)
  set.filter_map { |coords|
    if (p = in_pipes(grid, coords)).size == 2
      [coords, OpensToSym[p]]
    elsif (newc = OpensToSym[open_set(grid, coords)]) && newc != '.'
      [coords, newc]
    else
      nil
    end
  }.to_set
end

g = Matrix[*File.read('input').lines.map(&:chomp).map(&:chars)]

CYCLE_LENGTH = g.count { |e| e != '#' }

to_explore = g.each_with_index.find_all { |e, _, _| e == '.' }.map { |_, i, j| i + j*1i }.to_set
size = to_explore.size
new_size = 0
while size != new_size
  size = new_size
  forced = forced_pos(g, to_explore)
  forced.each { |coords, c| g[*coords.rect] = c }
  to_explore -= forced.map(&:first)
  new_size = to_explore.size
end
#print_grid(g)
p cost(g)

# Find remaining connected empty patches
patches = []
to_group = g.each_with_index.find_all { |e, _, _| e == '.' }.map { |_, i, j| i + j*1i }.to_set
while !to_group.empty?
  patch = Set[to_group.first]
  q = patch.dup
  while !q.empty?
    pos = q.first
    q.delete(pos)
    inter = to_group & empty_halo(g, pos)
    q.merge(inter)
    patch.merge(inter)
    to_group -= inter
  end
  patches << patch
end

# DFS of legal combinations in a small patch
# All positions populated, all pipes correctly connected
def get_candidates(grid, set)
  if set.size == 0
    [Set.new]
  else
    pos = set.first
    pipes = in_pipes(grid, pos)
    if pipes.size > 2 # Invalid configuration
      []
    else
      new_set = set - [pos]
      if pipes.size == 2
        [pipes]
      elsif pipes.size == 1
        pipes.to_a.product((open_set(grid, pos) - pipes).to_a).map(&:to_set)
      else
        open_set(grid, pos).to_a.combination(2).map(&:to_set)
      end.filter_map do |ends|
        if c = OpensToSym[ends]
          grid[*pos.rect] = c
          candidates = get_candidates(grid, new_set)
          grid[*pos.rect] = '.'
          !candidates.empty? && candidates.map { |candidate| candidate + Set[[pos, c]] }
        else
          nil
        end
      end.flatten
    end
  end
end

# Compute the length of a cycle or nil if it is broken
def cycle_length(grid, coords)
  s_coords = coords
  c = grid[*coords.rect]
  in_dir = Opens[c].first
  length = 0
  loop do
    return nil if c == '.'
    c = grid[*coords.rect]
    out_dir = (Opens[c] - [in_dir]).first
    in_dir = Opp[out_dir]
    coords = coords + Dirs[out_dir]
    length += 1
    break if s_coords == coords
  end
  length
end

# For each patch, find all solutions of patch that do not violate local constraints
# and do not directly introduce loops. Removing cycles halves the time.
to_explore = patches.map do |patch|
  get_candidates(g, patch).reject do |candidate|
    candidate.each { |coords, c| g[*coords.rect] = c }
    res = candidate.any? { |coords, _| (l = cycle_length(g, coords)) && l != CYCLE_LENGTH }
    candidate.each { |coords, c| g[*coords.rect] = '.' }
    res
  end
end

# DFS of the patches combination, with early stop if a cycle is found
def find_patch_set(grid, patches)
  if patch = patches.first
    patch.each { |candidate|
      candidate.each { |coords, c| grid[*coords.rect] = c }
      next if candidate.any? { |coords, _| (l = cycle_length(grid, coords)) && l != CYCLE_LENGTH }
      find_patch_set(grid, patches[1..-1])
      candidate.each { |coords, c| grid[*coords.rect] = '.' }
    }
  else
    _, pi, pj = grid.each_with_index.find { |e, i, j| e != '#' }
    throw(:found, true) if CYCLE_LENGTH == cycle_length(grid, Complex(pi, pj))
  end
end

res = catch(:found) do
  find_patch_set(g, to_explore)
  false
end

raise "Not found!" unless res

#puts '--------------------------------------------------------------------'
#print_grid(g)
p cost(g)
