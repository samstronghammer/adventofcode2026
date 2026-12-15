package.path = "../lib/?.lua;" .. package.path


require("set")
require("vec")
require("map")
PriorityQueue = require("PriorityQueue")

-- Dijkstra, calculating distance from goal to everywhere else
local solve_goal = function (grid, goal)
  local dist = Map.new()
  dist:add(goal, 0)
  local q = PriorityQueue("min")
  q:enqueue(goal, 0)
  while not q:empty() do
    local u, p = q:dequeue()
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
  return dist
end

local solve = function (grid, robots, goals)
  local all_dist = Map.new()
  for goal in goals:iter() do
    local dist = solve_goal(grid, goal) 
    for loc, d in pairs(dist) do
      all_dist:add(loc, d)
    end
  end
  local total = robots:map(function(r) return all_dist:get(r) end):sum()
  return total, all_dist
end

local calc_neighbors = function(grid, robots)
  local neighbors = List.new()
  for delta in Vec.RC.ADJ4:iter() do
    local new_robots = List.new()
    for robot in robots:iter() do
      local new_robot = robot + delta
      if grid:has(new_robot) then
        new_robots:append(new_robot)
      else
        new_robots:append(robot)
      end
    end
    neighbors:append(new_robots)
  end
  return neighbors
end

local h = function(robots, dist)
  local worst = 0
  for robot in robots:iter() do
    worst = math.max(worst, dist:get(robot))
  end
  return worst
end

-- g_score: currently known best path to location
-- f_score: g_score + h(location)
local solve_2 = function (grid, robots, goals, simple_dist)
  local g_score = Map.new()
  local f_score = Map.new()
  g_score:add(robots, 0)
  f_score:add(robots, h(robots, simple_dist))
  local q = PriorityQueue("min")
  q:enqueue(robots, f_score:get(robots))
  while not q:empty() do
    local u, p = q:dequeue()
    if u:all(function(robot) return simple_dist:get(robot) == 0 end) then
      return p
    end
    for neighbor in calc_neighbors(grid, u):iter() do 
      local tentative_g_score = g_score:get(u) + 1
      if not g_score:has(neighbor) or tentative_g_score < g_score:get(neighbor) then
        g_score:add(neighbor, tentative_g_score)
        f_score:add(neighbor, tentative_g_score + h(neighbor, simple_dist))
        if q:contains(neighbor) then
          q:update(neighbor, f_score:get(neighbor))
        else
          q:enqueue(neighbor, f_score:get(neighbor))
        end
      end
    end
  end
  return -1 
end

local grid = Map.new()
local robots = List.new()
local goals = List.new()
local row = 0
local col = 0
local total_moves = 1
local total_moves_2 = 1

for line in io.lines("./in.txt") do
  if line == "" then
    local p1, dist = solve(grid, robots, goals)
    total_moves = total_moves * p1
    total_moves_2 = total_moves_2 * solve_2(grid, robots, goals, dist)
    grid = Map.new()
    robots = List.new()
    goals = List.new()
    row = 0
  else
    row = row + 1
    col = 0
    for tok in string.gmatch(line, ".") do
      col = col + 1
      if tok == "S" then
        goals:append(Vec.new(row, col))
      end
      if tok == "@" then
        robots:append(Vec.new(row, col))
      end
      if tok == "." or tok == "S" or tok == "@" then
        grid:add(Vec.new(row, col), ".")
      end
    end
  end
end
local p1, dist = solve(grid, robots, goals)
total_moves = total_moves * p1
total_moves_2 = total_moves_2 * solve_2(grid, robots, goals, dist)

print("Part 1:", total_moves)
print("Part 2:", total_moves_2)
