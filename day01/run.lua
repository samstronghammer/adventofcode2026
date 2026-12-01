local counts = {}
for line in io.lines("./in.txt") do
  local id = tonumber(line) or error(string.format("Failed to parse '%s'", line))
  counts[id] = (counts[id] or 0) + 1
end
local count_list = {}
for key, value in pairs(counts) do
  table.insert(count_list, {key, value})
end
table.sort(count_list, function(a, b)
  return a[2] > b[2]
end)
print("Part 1:", count_list[1][1] * count_list[2][1] * count_list[3][1])
print("Part 2:", count_list[#count_list][1] * count_list[#count_list - 1][1] * count_list[#count_list - 2][1])
