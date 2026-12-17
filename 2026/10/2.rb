require 'matrix'
require 'sorted_set'
regions = File.read('ref').each_line("\n\n", chomp: true).map { |region| Matrix[*region.each_line(chomp: true).map(&:chars)] }
robots = regions.map { |region| region.each_with_index.find_all { |e, _, _| e == '@' } }
sheds  = regions.map { |region| region.each_with_index.find_all { |e, _, _| e == 'S' } }

Directions = [1,-1,-1i,+1i]

def find(region, char)
  region.each_with_index.find_all { |e, _, _| e == char }.map { |_, i, j| i + j*1i }
end

def distances_from_shed(region)
  sheds  = find(region, 'S')
  costs, q = sheds.reduce([{}, []]) do |(costs, q), pos|
    q.push pos
    costs[pos] = 0
    [costs, q]
  end
  while !q.empty?
    node = q.shift
    new_nodes = Directions.map { |d| node + d }.
     reject { |pos| region[*pos.rect] == '#' || costs.include?(pos) }.
     map { |pos| [pos, costs[node]+1] }.to_h
    q += new_nodes.keys
    costs.merge!(new_nodes)
  end
  costs
end

def distance_from_shed(costs, node)
  node.map { |pos| costs[pos] }.sum
end

def distances(region)
  costs = distances_from_shed(region)
  distance_from_shed(costs, find(region, '@'))
end

def q_insert(q, elem, &comparator)
  idx = q.bsearch_index { |prior| comparator[prior, elem] >= 0 }
  idx ? q.insert(idx, elem) : q.push(elem)
end

def paths_to_sheds(region, costs)
  robots = find(region, '@')
  robots.map do |r|
    path = []
    loop do
      dir = Directions.select { |d| costs[r + d] }.sort { |a, b| costs[r + a] <=> costs[r + b] }.first
      path.push [r, dir]
      r += dir
      break if costs[r] == 0
    end
    path
  end
end

def time(region)
  costs = distances_from_shed(region)
  p paths_to_sheds(region, costs)
end

p regions.map(&method(:distances)).reduce(:*)
p regions.map(&method(:time)).reduce(:*)
