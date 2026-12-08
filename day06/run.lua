package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")
require("vector")

local edges = collect:new({})
for line in io.lines("./in.txt") do
  local nums = collect:new({})
  for num_str in string.gmatch(line, "%d+") do nums:append(tonumber(num_str, 10)) end
  local from_id = nums:get(1)
  if not edges:has(from_id) then
    edges:put(from_id, collect:new({}))
  end
  for i = 2,#nums.table do
    local to_id = nums:get(i)
    if not edges:has(to_id) then
      edges:put(to_id, collect:new({}))
    end

    edges:get(from_id):put(to_id, true)
    edges:get(to_id):put(from_id, true)
  end
end

-- row, then column keys
local location_map = collect:new({})
location_map:append(collect:new({}))
local start_corner = nil
edges:each(function(k, v)
  if v:count() == 2 then
    start_corner = k
    return false
  end
end)

local seen = collect:new({})
local frontier_id = start_corner

while true do
  seen:put(frontier_id, true)
  location_map:get(1):append(frontier_id)
  if frontier_id ~= start_corner and edges:get(frontier_id):count() == 2 then
    break
  end
  local new_frontier = nil
  edges:get(frontier_id):each(function(k, _) 
    if edges:get(k):count() < 4 and not seen:has(k) then
      new_frontier = k
      return false
    end
  end)
  frontier_id = new_frontier
end

local i = 1
while true do
  location_map:append(collect:new({}))
  local row = location_map:get(i)
  row:each(function (_, v)
    edges:get(v):each(function(neighbor, _)
      if not seen:has(neighbor) then
        seen:put(neighbor, true)
        location_map:get(i + 1):append(neighbor)
        return false
      end
    end)
  end)
  if seen:count() == edges:count() then break end
  i = i + 1
end

local id_to_vec = collect:new({})
for row = 1,#location_map.table do
  local row_list = location_map:get(row)
  for col = 1,#row_list.table do
    local id = row_list:get(col)
    id_to_vec:put(id, Vector(row, col))
  end
end

local middle_index = 1 + location_map:count() // 2
print(location_map:get(middle_index):get(middle_index))
print(id_to_vec:get(1):toString())
print(id_to_vec:get(2):toString())
print(id_to_vec:get(3):toString())
print(id_to_vec:get(2026):toString())

print("Part 1:", "")
print("Part 2:", "")
