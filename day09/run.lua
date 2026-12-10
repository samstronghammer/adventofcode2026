package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")
require("vector")

-- ideas for improvement:
-- Traces only ever grow and merge. I'm fully recalculating them on every validity step, when I could instead have trace ids for every location,
-- so when any change happens to the grid I can quickly update the trace id store. 
-- Copying the grid is heavy. Perhaps makes sense to make everything mutate, but also undoable so if something fails it can be undone.

local grid = collect:new()
local num_walls = 0

for line in io.lines("./in.txt") do
  local row = collect:new()
  for tok in string.gmatch(line, ".") do
    row:append(tok)
    if tok == "#" then
      num_walls = num_walls + 1
    end
  end
  grid:append(row)
end

local board_size = #grid.table * grid:get(1):count() - num_walls

-- row, col
local directions = collect:new({
  left = Vector(0, -1),
  right = Vector(0, 1),
  up = Vector(-1, 0),
  down = Vector(1, 0),
})

local inverse_directions = collect:new({
  left = "right",
  right = "left",
  up = "down",
  down = "up",
})

local trace_connections = collect:new({
  ["|"] = collect:new({left="wall", right="wall", up="trace", down="trace", factor=2}),
  ["-"] = collect:new({left="trace", right="trace", up="wall", down="wall", factor=3}),
  ["F"] = collect:new({left="wall", right="trace", up="wall", down="trace", factor=5}),
  ["7"] = collect:new({left="trace", right="wall", up="wall", down="trace", factor=7}),
  ["L"] = collect:new({left="wall", right="trace", up="trace", down="wall", factor=11}),
  ["J"] = collect:new({left="trace", right="wall", up="trace", down="wall", factor=13}),
  ["#"] = collect:new({left="wall", right="wall", up="wall", down="wall", factor=0}),
  ["."] = collect:new({left="unk", right="unk", up="unk", down="unk", factor=0}),
})

local calc_char_print_time = function(c, loc)
  return trace_connections:get(c):get("factor") * (1 + (loc.x - 1) + (loc.y - 1) * 1000)
end

local calc_grid_print_time = function(grid)
  local total = 0
  grid:eachi(function(row_index, row_list)
    row_list:eachi(function (col_index, char)
      total = total + calc_char_print_time(char, Vector(row_index, col_index))
    end)
  end)
  return total
end

local follow_trace = function(grid, start_prev_loc, start_loc)
  local curr_loc = start_loc
  local prev_loc = start_prev_loc
  local path = collect:new({start_loc})
  while true do
    local char = grid:get(curr_loc.x):get(curr_loc.y)
    if char == "." then
      return path
    end
    path:append(curr_loc)
    local data = trace_connections:get(char)
    local vec_options = data:filter(function (_, type) return type == "trace" end):keys():map(function (k, v) return k, directions:get(v) + curr_loc end)
    local choice = prev_loc ~= vec_options:get(1) and vec_options:get(1) or vec_options:get(2)
    prev_loc = curr_loc
    curr_loc = choice
    if curr_loc == start_loc then
      break
    end
  end
  return path
end

local calc_trace = function(grid, start_loc) -- {locations: vec[], size: number, finished: boolean}
  local locations = collect:new()
  local size = 0
  local finished = false
  local char = grid:get(start_loc.x):get(start_loc.y)
  if char ~= "." and char ~= "#" then
    local data = trace_connections:get(char)
    local vec_options = data:filter(function (_, type) return type == "trace" end):keys():map(function (k, v) return k, directions:get(v) + start_loc end)
    local trace1 = follow_trace(grid, start_loc, vec_options:get(1))
    local last_in_trace1 = trace1:get(#trace1.table)
    if last_in_trace1 == start_loc then
      size = #trace1.table
      finished = true
      locations = trace1
    else
      local trace2 = follow_trace(grid, start_loc, vec_options:get(2))
      locations = trace1:reverse()
      locations:append(start_loc)
      trace2:each(function (_, v)
        locations:append(v)
      end)
      size = #trace1.table + 1 + #trace2.table
    end
  end
  return collect:new({locations = locations, size = size, finished = finished})
end

local calc_trace_info = function(grid)
  local traces = collect:new() -- {locations: vec[], size: number, finished: boolean}
  local seen = collect:new() -- vec string
  grid:eachi(function(row_index, row_list)
    row_list:eachi(function (col_index, char)
      if char == "#" then return end
      local vec = Vector(row_index, col_index)
      if seen:has(vec:toString()) then return end
      local new_trace = calc_trace(grid, vec)
      new_trace:get("locations"):each(function (_, loc)
        seen:put(loc:toString(), true)
      end)
      traces:append(new_trace)
    end)
  end)
  return traces
end

local get_connection = function(grid, loc, direction)
  local new_loc = loc + directions:get(direction)
  local new_char = grid:get(new_loc.x, collect:new()):get(new_loc.y, "#")
  local inv_dir = inverse_directions:get(direction)
  return trace_connections:get(new_char):get(inv_dir)
end

local clone_grid = function(grid)
  return grid:map(function (k, v) return k, v:clone() end)
end

local solve_determistic_in_place = function(grid)
  local working = true
  while working do
    working = false
    grid:eachi(function(row_index, row_list)
      row_list:eachi(function (col_index, char)
        if char ~= "." then return end
        local connections = collect:new()
        directions:each(function (dir, _)
          connections:put(dir, get_connection(grid, Vector(row_index, col_index), dir))
        end)
        local num_walls = connections:filter(function (_, v) return v == "wall" end):count()
        if (num_walls == 2) then
          local new_char = trace_connections:search(function (_, data)
            return connections:every(function (k, v)
              local data_val = data:get(k)
              return (v == "wall" and data_val == "wall") or (v ~= "wall" and data_val == "trace")
            end)
          end)
          grid:get(row_index):put(col_index, new_char)
          working = true
          return
        end
        local num_traces = connections:filter(function(_, v) return v == "trace" end):count()
        if (num_traces == 2) then
          local new_char = trace_connections:search(function(_, data)
            return connections:every(function(k, v)
              local data_val = data:get(k)
              return (v == "trace" and data_val == "trace") or (v ~= "trace" and data_val ~= "trace")
            end)
          end)
          grid:get(row_index):put(col_index, new_char)
          working = true
          return
        end
      end)
    end)
  end
end

local get_grid_state = function(grid)
  -- Return "solved" | "invalid" | "unsolved"
  local traces = calc_trace_info(grid)
  local invalid = false
  local solved = true
  traces:each(function (_, trace)
    if not trace:get("finished") then
      solved = false
      return
    end
    if trace:get("size") < board_size then
      invalid = true
      return false
    end
  end)
  if invalid then
    return "invalid"
  end
  if solved then
    return "solved"
  end
  return "unsolved"
end

local num_unk = function(grid)
  local unk = 0
  grid:each(function (_, row)
    row:each(function (_, char) 
      if char == "." then unk = unk + 1 end
    end)
  end)
  return unk
end


local p_i = 0
local print_grid = function(grid)
  print("Index:", p_i, "Unknown:", num_unk(grid), "Board size:", board_size)
  p_i = p_i + 1
  -- grid:each(function (_, row)
  --   print(row:implode(""))
  -- end)
end



SolveP2 = function(original_grid)
  print_grid(original_grid)
  local grid = clone_grid(original_grid)
  solve_determistic_in_place(grid)
  local grid_state = get_grid_state(grid)
  if (grid_state == "invalid") then
    return nil
  end
  if (grid_state == "solved") then
    return grid
  end
  local result = nil
  local done = false
  grid:eachi(function(row_index, row_list)
    row_list:eachi(function (col_index, char)
      if char ~= "." then return end
      local connections = collect:new()
      directions:each(function (dir, _)
        connections:put(dir, get_connection(grid, Vector(row_index, col_index), dir))
      end)
      local num_unk = connections:filter(function (_, v) return v == "unk" end):count()
      if num_unk ~= 2 then return end
      trace_connections:each(function(c, data)
        local is_match = connections:every(function(k, v)
          local data_val = data:get(k)
          return (v == "trace" and data_val == "trace") or (v == "wall" and data_val == "wall") or v == "unk"
        end)
        if is_match then
          grid:get(row_index):put(col_index, c)
          local new_result = SolveP2(grid)
          if new_result ~= nil then
            result = new_result
          end
          grid:get(row_index):put(col_index, char)
        end
      end)
      done = true
      return false
    end)
    if done then
      return false
    end
  end)
  return result
end


solve_determistic_in_place(grid)
print("Part 1", calc_grid_print_time(grid))
print_grid(grid)
local grid2 = SolveP2(grid)
if grid2 ~= nil then
  print("Part 2", calc_grid_print_time(grid2))
end
-- print(grid)
-- print(calc_trace_size(grid, Vector(1, 1)))
-- print(calc_trace_size(grid, Vector(1, 3)))


-- print("Part 2:", )
