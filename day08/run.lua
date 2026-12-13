package.path = "../lib/?.lua;" .. package.path

require("list")

local parts = List.new()

for line in io.lines("./in.txt") do
  for tok in string.gmatch(line, "%S+$") do
    parts:append(tok)
  end
end

SolveIndex = function(seed, index)
  if index <= string.len(seed) then
    return string.sub(seed, index, index)
  end
  local n = math.ceil(-0.5+math.sqrt(0.25+2*(index - string.len(seed))))
  local dist_from_end = math.floor(n*(n+1)/2 - (index - string.len(seed)) + 0.5)
  return SolveIndex(seed, n + dist_from_end)
end

local solve = function(seed, start, length)
  local s = ""
  for i = start,(start + length - 1) do
    s = s .. SolveIndex(seed, i)
  end
  return s
end

local input_seed = parts[1]
local start_index = tonumber(parts[2], 10)
local password_length = tonumber(parts[3], 10)

print("Part 1:", solve(input_seed, start_index, password_length))
print("Part 2:", solve(input_seed, start_index + 100000000000000, password_length))
