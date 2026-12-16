package.path = "../lib/?.lua;" .. package.path


require("set")
require("vec")
require("map")
PriorityQueue = require("PriorityQueue")


local rooms = Map.new()
local id = nil
local simple_grid = Map.new()
local recursive_grid = Map.new()
local row = 0
local col = 0

local flush = function()
  rooms:add(id, Map.new({
    ["simple_grid"] = simple_grid,
    ["recursive_grid"] = recursive_grid,
    ["max_row"] = row,
    ["max_col"] = col, 
  }))
  id = nil
  simple_grid = Map.new()
  recursive_grid = Map.new()
end

for line in io.lines("./in.txt") do
  if line == "" then
    row = 0
  else
    row = row + 1
    col = 0
    if string.find(line, 'Room "') then
      if id ~= nil then
        flush()
      end
      id = string.sub(line, 7, 7)
    else
      for tok in string.gmatch(line, ".") do
        col = col + 1
        if tok == "." then
          simple_grid:add(Vec.new(row, col), tok)
        elseif tok == "#" then
          -- noop
        else
          recursive_grid:add(Vec.new(row, col), tok)
        end
      end
    end
  end
end
flush()

local max_row = row
local max_col = col
if max_row ~= max_col then error("unexpected shape") end
local middle_i = (max_row + 1) // 2
local middle_vec = Vec.new(middle_i, middle_i)
local middle_vec_offset = Vec.new(middle_i - 1, middle_i - 1)
local left_entrance = Vec.RC.LEFT
local right_entrance = Vec.RC.RIGHT
local top_entrance = Vec.RC.UP
local bottom_entrance = Vec.RC.DOWN
local simple_entrances = Vec.RC.ADJ4

local calc_dist = function (grid, start, goal)
  local dist = Map.new()
  dist:add(start, 0)
  local q = PriorityQueue("min")
  q:enqueue(start, 0)
  while not q:empty() do
    local u, p = q:dequeue()
    if u == goal then
      return p
    end
    local alt = p + 1
    for neighbor in u:adj4():iter() do 
      if grid:has(neighbor) and (not dist:has(neighbor) or alt < dist:get(neighbor)) then
        dist:add(neighbor, alt)
        if q:contains(neighbor) then
          q:update(neighbor, alt)
        else
          q:enqueue(neighbor, alt)
        end
      end
    end
  end
  return -1
end

local calc_rec_dist = function (room, start_dir, goal_dir, dist_index)
  local start = List.new(middle_vec + start_dir * middle_vec_offset, start_dir)
  local goal = List.new(middle_vec + goal_dir * middle_vec_offset, goal_dir)
  local dist = Map.new()
  dist:add(start, 0)
  local q = PriorityQueue("min")
  q:enqueue(start, 0)
  while not q:empty() do
    local u, p = q:dequeue()
    if u == goal then
      return p
    end
    -- Options: move to different direction (3), cross into nextdoor room (1)
    local pos = u[1]
    local dir = u[2]
    local char = room:get("recursive_grid"):get(pos)
    local rec_room = rooms:get(char)
    local rec_dists = rec_room:get("dists")[dist_index]
    for new_dir in Vec.RC.ADJ4:iter() do 
      if new_dir ~= dir then 
        local walk_distance = rec_dists:get(dir):get(new_dir)
        if walk_distance ~= nil then
          local alt = p + walk_distance
          local neighbor = List.new(pos, new_dir)
          if (not dist:has(neighbor) or alt < dist:get(neighbor)) then
            dist:add(neighbor, alt)
            if q:contains(neighbor) then
              q:update(neighbor, alt)
            else
              q:enqueue(neighbor, alt)
            end
          end
        end
      end
    end
    local neighbor = List.new(pos + dir, -dir)
    local alt = p + 1
    if room:get("recursive_grid"):has(neighbor[1]) and (not dist:has(neighbor) or alt < dist:get(neighbor)) then
      dist:add(neighbor, alt)
      if q:contains(neighbor) then
        q:update(neighbor, alt)
      else
        q:enqueue(neighbor, alt)
      end
    end
  end
  return -1
end

local solve_rec_grid = function(room, dist_index)
  local dists = Map.new()
  for e in simple_entrances:iter() do
    dists:add(e, Map.new())
  end
  for i = 1,3 do
    local e1 = simple_entrances[i]
    for j = (i + 1),4 do
      local e2 = simple_entrances[j]
      local d = calc_rec_dist(room, e1, e2, dist_index)
      if d ~= -1 then
        dists:get(e1):add(e2, d)
        dists:get(e2):add(e1, d)
      end
    end
  end
  return dists
end

local solve_simple_grid = function(grid)
  local dists = Map.new()
  for e in simple_entrances:iter() do
    dists:add(e, Map.new())
  end
  for i = 1, 3 do
    local e1 = simple_entrances[i]
    for j = (i + 1), 4 do
      local e2 = simple_entrances[j]
      local d = calc_dist(grid, middle_vec + e1 * middle_vec_offset, middle_vec + e2 * middle_vec_offset)
      if d ~= -1 then
        dists:get(e1):add(e2, d)
        dists:get(e2):add(e1, d)
      end
    end
  end
  return dists
end

local dists_to_char = function(dists)
  local num_connections = 0
  for e1, e2_map in pairs(dists) do
    num_connections = num_connections + #e2_map
  end
  num_connections = num_connections // 2
  if num_connections == 0 then -- empty
    return " "
  elseif num_connections == 1 then -- 1 pair
    if dists:get(left_entrance):has(top_entrance) then
      return "🮠"
    elseif dists:get(left_entrance):has(right_entrance) then
      return "─"
    elseif dists:get(left_entrance):has(bottom_entrance) then
      return "🮢"
    elseif dists:get(top_entrance):has(right_entrance) then
      return "🮡"
    elseif dists:get(top_entrance):has(bottom_entrance) then
      return "│"
    elseif dists:get(right_entrance):has(bottom_entrance) then
      return "🮣"
    else
      error("unexpected")
    end
  elseif num_connections == 2 then -- 2 pair
    if dists:get(left_entrance):has(top_entrance) then
      return "🮨"
    elseif dists:get(left_entrance):has(bottom_entrance) then
      return "🮩"
    else
      error("unexpected")
    end
  elseif num_connections == 3 then -- 3 connected
    if #dists:get(top_entrance) == 0 then
      return "┬"
    elseif #dists:get(left_entrance) == 0 then
      return "├"
    elseif #dists:get(right_entrance) == 0 then
      return "┤"
    elseif #dists:get(bottom_entrance) == 0 then
      return "┴"
    else
      error("unexpected")
    end
  elseif num_connections == 6 then -- all 4 connected
    return "┼"
  else
    error("unexpected: " .. tostring(num_connections))
  end
end

local print_grid = function(grid)
  local s = ""
  for row = 1,max_row do
    for col = 1,max_col do
      s = s .. (grid:get(Vec.new(row, col)) or "#")
    end
    s = s .. "\n"
  end
  print(s)
end

local pretty_print_recursive_room = function(room, i)
  local s = ""
  for col = 0,max_col + 1 do
    s = s .. "█"
  end
  s = s .. "\n"
  for row = 1,max_row do
    s = s .. "█"
    for col = 1,max_col do
      local other_id = room:get("recursive_grid"):get(Vec.new(row, col))
      local other_room_char = rooms:get(other_id):get("char")[i]
      s = s .. other_room_char
    end
    s = s .. "█\n"
  end
  for col = 0,max_col + 1 do
    s = s .. "█"
  end
  s = s .. "\n"
  print(s)
end

for id, room in pairs(rooms) do
  room:add("dists", List.new(solve_simple_grid(room:get("simple_grid"))))
  room:add("char", List.new(dists_to_char(room:get("dists")[1])))
end

for i = 1,9 do
  for id, room in pairs(rooms) do
    room:get("dists"):append(solve_rec_grid(room, i))
    room:get("char"):append(dists_to_char(room:get("dists")[i + 1]))
  end
end

print("Part 1:", rooms:get("T"):get("dists")[10]:get(left_entrance):get(right_entrance))
