input = File.read('input').lines.map { |l| l.split(' ').last }
Seed, start, length = input.first, *input[1..-1].map(&:to_i)

i = 1
pass = Seed
while pass.size < start + length
  pass += pass[(i - 1)...(2 * i - 1)].reverse
  i += 1
end
puts pass[(start - 1)...(start + length - 1)]

def compute(pos)
  return Seed[pos] if pos < Seed.size
  pos = pos - Seed.size
  parent = (-1 + Math.sqrt(1 + 8 * pos)) / 2
  step = parent.floor
  pref = step * (step + 1) / 2
  new_pos = step - (pos - pref)
  compute(step + new_pos)
end

start += 100000000000000
puts ((start - 1)...(start + length - 1)).map(&method(:compute)).join
