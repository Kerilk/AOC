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
  costs, q = sheds.reduce([{}, Set.new]) do |(costs, q), pos|
    q.add(pos)
    costs[pos] = 0
    [costs, q]
  end
  while !q.empty?
    node = q.first
    q.delete(node)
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

def time(region)
  base_costs = distances_from_shed(region)
  robots = find(region, '@')
  sheds  = find(region, 'S')
  costs  = { }
  robots_distance = distance_from_shed(base_costs, robots)
  q      = [[0, robots_distance, robots]]
  #q      = [[0, robots]]
  #while !q.empty? && !costs[sheds]
  while !costs[sheds]
    v = q.shift
    cost, _, node = *v
    #next if cost >= costs.fetch(sheds, Float::INFINITY) || cost >= costs.fetch(node, Float::INFINITY)
    #next if cost >= costs.fetch(sheds, Float::INFINITY) || cost >= costs.fetch(node, Float::INFINITY)
    costs[node] = cost
    cost += 1
    Directions.map do |d|
     node.map do |p|
       new_p = p + d
       region[*new_p.rect] != '#' ? new_p : p
     end
    end.each do |new_node|
      elem = [cost, distance_from_shed(base_costs, new_node), new_node]
      q.push(elem) unless costs[new_node] || elem[1] > robots_distance
      #q.push([cost, new_node]) unless costs[new_node]
#      q_insert(q, [cost, distance_from_shed(base_costs, new_node), new_node]) do |a, b|
#        r = (a[0] <=> b[0])
#        r.zero? ? a[1] <=> b[1] : r
#      end
    end
  end
  p costs[sheds]
end

p regions.map(&method(:distances)).reduce(:*)
p regions.map(&method(:time)).reduce(:*)
