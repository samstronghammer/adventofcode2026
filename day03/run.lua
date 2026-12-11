package.path = "../lib/?.lua;" .. package.path

require("vec")
require("set")

local locations = Set.empty(function(v) return v:tostring() end)
local row = 0
local col = 0
for line in io.lines("./in.txt") do
  col = 0
  for c in line:gmatch "." do
    if c == "#" then
      locations:add(Vec.new(row, col))
    end
    col = col + 1
  end
  row = row + 1
end

local squares = 0
local squares2 = 0
for value in locations:values() do
  for value2 in locations:values() do
    if value2[1] < value[1] or value2[2] <= value[2] then
      -- skip these
    else 
      local delta = value2 - value
      local rotated = Vec.new(delta[2], -delta[1])
      if locations:has(value + rotated) and locations:has(value2 + rotated) then
        squares2 = squares2 + 1
        if value2[1] == value[1] then
          squares = squares + 1
        end
      end
    end
  end
end

print("Part 1:", squares)
print("Part 2:", squares2)

