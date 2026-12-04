W = 'roygbv'.chars.each_with_index.to_h
L = ("r" << File.read('input').chomp).chars
sum = lambda { |l| l.each_cons(2).map { |a, b| a == b ? W.size : (W[b] - W[a]) % W.size }.sum }
O = W.keys.rotate.reverse.each_with_index.to_h
p sum[L], sum[L.sort_by { |v| O[v] }]
