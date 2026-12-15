package.path = "../lib/?.lua;" .. package.path

require("map")
require("set")
require("vec")

local grid = Map.new()

local row = 0
local col = 0
for line in io.lines("./in.txt") do
  row = row + 1
  col = 0
  for tok in string.gmatch(line, ".") do
    col = col + 1
    if tok ~= "#" then
      grid:add(Vec.new(row, col), tok)
    end
  end
end

local board_size = #grid
local max_row = row
local max_col = col

local trace_factors = {["|"] = 2, ["-"] = 3, ["F"] = 5, ["7"] = 7, ["L"] = 11, ["J"] = 13, ["."] = 0}
local trace_pretty = {["|"] = "│", ["-"] = "─", ["F"] = "┌", ["7"] = "┐", ["L"] = "└", ["J"] = "┘", ["."] = "░", ["wall"] = "█"}

local trace_connections = Map.new({
  ["|"] = List.new(Vec.RC.UP, Vec.RC.DOWN),
  ["-"] = List.new(Vec.RC.LEFT, Vec.RC.RIGHT),
  ["F"] = List.new(Vec.RC.DOWN, Vec.RC.RIGHT),
  ["7"] = List.new(Vec.RC.DOWN, Vec.RC.LEFT),
  ["L"] = List.new(Vec.RC.UP, Vec.RC.RIGHT),
  ["J"] = List.new(Vec.RC.UP, Vec.RC.LEFT),
})

local calc_char_print_time = function(c, loc)
  return trace_factors[c] * (1 + (loc[1] - 1) + (loc[2] - 1) * 1000)
end

local calc_grid_print_time = function(grid)
  local total = 0
  for k, v in pairs(grid) do
    total = total + calc_char_print_time(v, k)
  end
  return total
end

local pretty_print = function(grid)
  local s = ""
  for row = 1,max_row do
    for col = 1,max_col do
      s = s .. (trace_pretty[grid:get(Vec.new(row, col))] or trace_pretty.wall)
    end
    s = s .. "\n"
  end
  print(s)
end

local pretty_print_blob = function(grid, blob)
  local s = ""
  for row = 1,max_row do
    for col = 1,max_col do
      local char = blob:get(Vec.new(row, col)) or grid:get(Vec.new(row, col))
      s = s .. (trace_pretty[char] or trace_pretty.wall)
    end
    s = s .. "\n"
  end
  print(s)
end

local calc_trace_options = function(grid, loc)
  local options = List.new()
  for trace_char, required_traces in pairs(trace_connections) do
    local is_option = true
    for delta in Vec.RC.ADJ4:iter() do
      local adj_char = grid:get(loc + delta)
      local state = nil
      if adj_char == nil then
        state = "wall"
      elseif adj_char == "." then
        state = "unk"
      else
        local is_trace = trace_connections:get(adj_char):has(-delta)
        if is_trace then
          state = "trace"
        else
          state = "wall"
        end
      end
      if required_traces:has(delta) then
        if state == "wall" then
          is_option = false
          break
        end
      else
        if state == "trace" then
          is_option = false
          break
        end
      end
    end
    if is_option then
      options:append(trace_char)
    end
  end
  return options
end

local solve_p1 = function(grid)
  local new_grid = grid:clone()
  local working = true
  while working do
    working = false
    for loc, old_char in pairs(grid) do
      local new_char = new_grid:get(loc)
      if new_char == "." then
        local options = calc_trace_options(new_grid, loc)
        if #options == 0 then
          return nil
        end
        if #options == 1 then
          new_grid:add(loc, options[1])
          working = true
        end
      end
    end
  end
  return new_grid
end

local follow_trace = function(grid, start_prev_loc, start_loc, extend)
  local curr_loc = start_loc
  local prev_loc = start_prev_loc
  local path = List.new()
  while true do
    local char = grid:get(curr_loc)
    if char == "." or char == nil then
      if extend then
        path:append(curr_loc)
      end
      return path
    end
    path:append(curr_loc)
    local trace_deltas = trace_connections:get(char)
    local vec_options = trace_deltas:map(function (delta) return delta + curr_loc end)
    local choice = prev_loc ~= vec_options[1] and vec_options[1] or vec_options[2]
    prev_loc = curr_loc
    curr_loc = choice
    if curr_loc == start_loc then
      break
    end
  end
  return path
end

local calc_trace = function(grid, start_loc, extend) -- {locations: vec[], finished: boolean}
  local locations = List.new()
  local finished = false
  local char = grid:get(start_loc)
  if char ~= "." and char ~= nil then
    local trace_deltas = trace_connections:get(char)
    local vec_options = trace_deltas:map(function (delta) return delta + start_loc end)
    local trace1 = follow_trace(grid, start_loc, vec_options[1], extend)
    local last_in_trace1 = trace1[#trace1]
    if last_in_trace1 == start_loc then
      finished = true
      locations = trace1
    else
      local trace2 = follow_trace(grid, start_loc, vec_options[2], extend)
      locations = trace1:reverse()
      locations:append(start_loc)
      locations = locations .. trace2
    end
  end
  return {locations = locations, finished = finished}
end

local calc_all_traces = function(grid, extend)
  local traces = List.new() -- {locations: vec[], finished: boolean}
  local seen = Set.new()
  for loc, char in pairs(grid) do
    if not seen:has(loc) and char ~= "." then
      local new_trace = calc_trace(grid, loc, extend)
      for new_seen_loc in new_trace.locations:iter() do
        seen:add(new_seen_loc)
      end
      traces:append(new_trace)
    end
  end
  return traces
end

local calc_blobs = function(grid)
  local remaining_unknown = Set.new()
  local remaining_unknown_list = List.new()
  for loc, c in pairs(grid) do
    if c == "." then
      remaining_unknown:add(loc)
      remaining_unknown_list:append(loc)
    end
  end
  local blobs = List.new()
  local i = 1
  for unknown in remaining_unknown_list:iter() do
    if remaining_unknown:has(unknown) then
      local blob = Set.new()
      local frontier = Set.new({unknown})
      while #frontier > 0 do
        blob = blob:union(frontier)
        local new_frontier = Set.new()
        for v in frontier:values():iter() do
          for neighbor in v:adj4():iter() do
            if not blob:has(neighbor) and remaining_unknown:has(neighbor) then
              new_frontier:add(neighbor)
            end
          end
        end
        frontier = new_frontier
      end
      blobs:append(blob)
      remaining_unknown = remaining_unknown:difference(blob)
    end
  end
  blobs:sort(function(b1, b2) return #b1 < #b2 end)
  return blobs
end

local is_solved = function(grid)
  for _, v in pairs(grid) do
    if v == "." then return false end
  end
  return true
end

calc_all_solutions = function(grid)
  local solutions = List.new()
  for loc, char in pairs(grid) do
    if char == "." then
      local options = calc_trace_options(grid, loc)
      if #options == 0 then
        return solutions -- empty
      end
      if #options == 1 then
        error("not possible")
      end
      for option in options:iter() do
        grid:add(loc, option)
        local easy_part_done = solve_p1(grid)
        if easy_part_done ~= nil then
          local rec_solutions = calc_all_solutions(easy_part_done)
          solutions = solutions .. rec_solutions
        end
        grid:add(loc, ".")
      end
      return solutions
    end
  end
  solutions:append(grid)
  return solutions -- this grid is solved already
end

local merge_traces = function(traces1, traces2)
  local all_traces = List.new()
  for trace1 in traces1:iter() do
    for trace2 in traces2:iter() do
    end
  end
  return all_traces
end

local traces_invalid = function(traces)
  for trace in traces:iter() do
    if trace.finished and #trace.locations < board_size then return true end
  end
  return false 
end

local blob_traces_invalid = function(blob_traces, other_traces)
  local all_traces = blob_traces .. other_traces
  for blob_trace in blob_traces:iter() do
    if blob_trace.finished and #blob_trace.locations < board_size then return true end
    if not blob_trace.finished then
      local curr_loc = blob_trace.locations[1]
      local curr_trace = blob_trace
      local moving = true
      while moving do 
        moving = false
        for trace in all_traces:iter() do
          if trace ~= curr_trace and (trace.locations[1] == curr_loc or trace.locations[#trace.locations] == curr_loc) then
            moving = true
            curr_trace = trace
            curr_loc = trace.locations[1] == curr_loc and trace.locations[#trace.locations] or trace.locations[1]
            break
          end
        end
        if moving and curr_trace == blob_trace then
          return true
        end
        if not moving then
          break
        end
      end
    end
  end
  return false
end

local calc_blob_solutions = function(grid, traces, blob, final)
  local big_blob_grid = Map.new()
  for loc in blob:values():iter() do
    for adj in loc:adj4():iter() do
      if grid:has(adj) then
        big_blob_grid:add(adj, grid:get(adj))
      end
    end
  end
  local unchecked_solutions = calc_all_solutions(big_blob_grid)
  local checked_solutions = List.new()
  for unchecked_sol in unchecked_solutions:iter() do
    local small_blob_grid = Map.new()
    for loc, char in pairs(unchecked_sol) do
      if blob:has(loc) then
        small_blob_grid:add(loc, char)
      end
    end
    local blob_traces = calc_all_traces(small_blob_grid, false)
    local invalid = blob_traces_invalid(blob_traces, traces)
    if final then
      local final_grid = grid:clone()
      for loc, char in pairs(small_blob_grid) do
        final_grid:add(loc, char)
      end
      local final_traces = calc_all_traces(final_grid, false)
      if #final_traces == 1 and final_traces[1].finished == true and #final_traces[1].locations == board_size then
        invalid = false
      end
    end
    if not invalid then
      checked_solutions:append(unchecked_sol)
    end
  end
  return checked_solutions

end

local new_grid = solve_p1(grid)
pretty_print(new_grid)
print(calc_grid_print_time(new_grid))
local traces = calc_all_traces(new_grid, true)
local blobs = calc_blobs(new_grid)
local blob_done_indexes = Set.new()

while #blob_done_indexes < #blobs do
  local moving = false
  for i = 1,#blobs do
    if not blob_done_indexes:has(i) then 
      local solutions = calc_blob_solutions(new_grid, traces, blobs[i], #blobs - #blob_done_indexes == 1)
      if #solutions == 1 then
        moving = true
        blob_done_indexes:add(i)
        for loc, char in pairs(solutions[1]) do
          new_grid:add(loc, char)
        end
        traces = calc_all_traces(new_grid, true)
        print("status remaining:", #blobs - #blob_done_indexes)
      end
    end
  end
  if not moving then break end
end

if #blobs > #blob_done_indexes then
  error("failed to finish solving")
end

pretty_print(new_grid)
print(calc_grid_print_time(new_grid))
