package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")

local line = io.lines("./in.txt")()

-- roygbv = 012345 mod 6

local color_to_number_table = collect:new({
  ["r"]=0,
  ["o"]=1,
  ["y"]=2,
  ["g"]=3,
  ["b"]=4,
  ["v"]=5,
})

local presence_dict = collect:new({})

local solve_p1 = function(s)
  local dist = 0
  local pos = 0
  for c in s:gmatch "." do
    presence_dict:put(c, true)
    local num = color_to_number_table:get(c) or error(string.format("Failed to parse '%s'", c))
    local diff = num > pos and num - pos or num - pos + 6
    dist = dist + diff
    pos = num
  end
  return dist
end

print("Part 1:", solve_p1(line))

local presence_string = presence_dict
  :keys()
  -- Need to rotate r to beginning, hence mod rotation
  :sort(function (a, b) return (color_to_number_table:get(a) + 5) % 6 > (color_to_number_table:get(b) + 5) % 6 end)
  :implode("")

print("Part 2:", solve_p1(presence_string) + (#line - #presence_string) * 6)
