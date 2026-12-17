require 'matrix'
regions = File.read('input').each_line("\n\n", chomp: true).map { |region| Matrix[*region.each_line(chomp: true).map(&:chars)] }
robots = regions.map { |region| region.each_with_index.find_all { |e, _, _| e == '@' } }
sheds  = regions.map { |region| region.each_with_index.find_all { |e, _, _| e == 'S' } }

Directions = [1,-1,-1i,+1i]

def find(region, char)
  region.each_with_index.find_all { |e, _, _| e == char }.map { |_, i, j| i + j*1i }
end

def robots(region) = find(region, '@')

def sheds(region) = find(region, 'S')

def distances(region)
  robots = robots(region)
  sheds  = sheds(region)
  costs, q = robots.reduce([{}, Set.new]) do |(costs, q), pos|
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
  sheds.map { |pos| costs[pos] }.sum
end

def time(region)
  robots = robots(region)
  sheds  = sheds(region)
  costs  = { robots => 0 }
  q      = Set[robots]
  while !q.empty?
    node = q.first
    q.delete(node)
    new_nodes = Directions.
      map do |d|
         node.map do |p|
           new_p = p + d
           region[*new_p.rect] != '#' ? new_p : p
         end
      end.
      reject { |new_node| costs.include?(new_node) }.
      map { |new_node| [new_node, costs[node]+1] }.to_h
    q += new_nodes.keys
    costs.merge!(new_nodes)
  end
  p costs[sheds]
end

p regions.map(&method(:distances)).reduce(:*)
p regions.map(&method(:time)).reduce(:*)
