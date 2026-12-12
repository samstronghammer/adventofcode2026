package.path = "../lib/?.lua;" .. package.path

require("map")
require("set")

local line = io.lines("./in.txt")()

-- roygbv = 012345 mod 6
local color_to_number_table = Map.new({
  r=0, o=1, y=2,
  g=3, b=4, v=5,
})
local p2_color_order = {"r", "v", "b", "g", "y", "o"}
local present = Set.new({})

local solve_p1 = function(s)
  local dist = 0
  local pos = 0
  for c in s:gmatch "." do
    present:add(c)
    local num = color_to_number_table:get(c) or error(string.format("Failed to parse '%s'", c))
    local diff = num > pos and num - pos or num - pos + 6
    dist = dist + diff
    pos = num
  end
  return dist
end

print("Part 1:", solve_p1(line))

local presence_string = ""
for _, v in ipairs(p2_color_order) do
  if present:has(v) then
    presence_string = presence_string .. v
  end
end

print("Part 2:", solve_p1(presence_string) + (#line - #presence_string) * 6)
