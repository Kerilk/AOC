E = File.read('input').lines.map(&:chomp).map { |l| l.split('-') }.map { |(a,b)| [a.to_i, b.split(',').map(&:to_i)] }.map { |a, b| [a].product(b) + b.product([a]) }.flatten(1)
G = E.reduce(Hash.new { |h, k| h[k] = [] }) { |memo, (a, b)| memo[a].push(b); memo }
N = E.flatten.to_set
S = Math.sqrt(N.size).round
def diagonal(n)
  g = Set[n]
  q = Set[n]
  (S-1).times do
    q2 = Set.new
    q.each { |a|
      G[a].each { |b|
        if !g.include?(b) && !q.include?(b)
          g.add(b)
          q2.add(b)
        end
      }
    }
    q = q2
  end
  q
end
p G.find_all { |k, v| v.size == 2 }.map(&:first).map(&method(:diagonal)).reduce(:&).first
