package.path = "../lib/?.lua;" .. package.path

require("vector")
local collect = require("collections")

local locations = collect:new()
local row = 0
local col = 0
for line in io.lines("./in.txt") do
  col = 0
  for c in line:gmatch "." do
    if c == "#" then
      local vec = Vector(row, col)
      locations:put(vec:toString(), vec)
    end
    col = col + 1
  end
  row = row + 1
end

local squares = 0
local squares2 = 0
locations:each(function(key, value) 
  locations:each(function(key2, value2) 
    if value2.x < value.x or value2.y <= value.y then
      return
    end
    local delta = value2 - value
    local rotated = Vector(delta.y, -delta.x)
    if locations:has((value + rotated):toString()) and locations:has((value2 + rotated):toString()) then
      squares2 = squares2 + 1
      if value2.x == value.x then
        squares = squares + 1
      end
    end
  end)
end)

print("Part 1:", squares)
print("Part 2:", squares2)

