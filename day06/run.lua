package.path = "../lib/?.lua;" .. package.path

require("vec")
require("map")
require("set")
require("list")

local edges = Map.new()
for line in io.lines("./in.txt") do
  local nums = List.new()
  for num_str in string.gmatch(line, "%d+") do nums:append(tonumber(num_str, 10)) end
  local from_id = nums[1]
  if not edges:has(from_id) then
    edges:add(from_id, Set.new())
  end
  for i = 2,#nums do
    local to_id = nums[i]
    if not edges:has(to_id) then
      edges:add(to_id, Set.new())
    end
    edges:get(from_id):add(to_id)
    edges:get(to_id):add(from_id)
  end
end

local location_map = Map.new()
local start_corner = nil
for k, v in pairs(edges) do
  if #v == 2 then
    start_corner = k
    break
  end
end

local seen = Set.new()
local frontier_id = start_corner
local column = 1

while true do
  seen:add(frontier_id)
  location_map:add(Vec.new(1, column), frontier_id)
  if frontier_id ~= start_corner and #edges:get(frontier_id) == 2 then
    break
  end
  column = column + 1
  local new_frontier = nil
  for neighbor in edges:get(frontier_id):values():iter() do
    if #edges:get(neighbor) < 4 and not seen:has(neighbor) then
      new_frontier = neighbor
      break
    end
  end
  frontier_id = new_frontier
end

local row = 1
while #seen ~= #edges do
  for col = 1,column do
    local prev_loc = Vec.new(row, col)
    local prev_id = location_map:get(prev_loc)
    for neighbor_id in edges:get(prev_id):values():iter() do
      if not seen:has(neighbor_id) then
        seen:add(neighbor_id)
        location_map:add(Vec.new(row + 1, col), neighbor_id)
        break
      end
    end
  end
  row = row + 1
end

local id_to_vec = Map.new()
for vec, id in pairs(location_map) do
  id_to_vec:add(id, vec)
end

local middle_index = 1 + math.floor(math.sqrt(#location_map) / 2)
print("Part 1:", location_map:get(Vec.new(middle_index, middle_index)))

local rotate = function(v)
  return Vec.new(v[2], -v[1])
end

local map_location = function(id, rotate_times, flip, translate)
  local loc = id_to_vec:get(id)
  if flip then loc = loc * Vec.new(-1, 1) end
  for r = 1,rotate_times do
    loc = rotate(loc)
  end
  return loc + translate
end

local expected = Map.new({[1]=Vec.new(47, 30), [2]=Vec.new(29, 59), [3]=Vec.new(56, 35)})

local solve_2026 = function(rotate_times, flip)
  local translate = expected:get(1) - map_location(1, rotate_times, flip, Vec.new(0, 0))
  if expected:get(2) == map_location(2, rotate_times, flip, translate) and expected:get(3) == map_location(3, rotate_times, flip, translate) then
    return map_location(2026, rotate_times, flip, translate)
  end
  return nil
end

local solve_p2 = function()
  for r = 0, 3 do
    for flip = 1, 2 do
      local ans = solve_2026(r, flip == 1)
      if ans ~= nil then
        return ans
      end
    end
  end
end

local ans = solve_p2()
print("Part 2:", string.format("%d,%d", ans[1], ans[2]))
