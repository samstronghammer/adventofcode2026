package.path = "../lib/?.lua;" .. package.path

-- Future work idea-- tree walk the equations to find all the variables that are needed to solve
-- the "X" and "SHOVEL", then toss out all equations that don't touch those variables. 
-- Could be helpful, depending on the puzzle construction.

require("vec")
require("map")
require("set")
require("list")
require("tuple")

local Equation = {}

function Equation.new(id_to_coeff, v)
  return setmetatable({id_to_coeff = id_to_coeff, v = v}, { __index = Equation, __tostring = Equation.tostring })
end

function Equation:clone()
  return Equation.new(self.id_to_coeff:clone(), self.v:clone())
end

function Equation:tostring()
  local s = ""
  local sep = ""
  for id, coeff in pairs(self.id_to_coeff) do
    if coeff > 0 then
      s = s .. sep .. string.format("+%d%s", coeff, id)
    else
      s = s .. sep .. string.format("-%d%s", coeff * -1, id)
    end
    sep = " "
  end
  s = s .. " = " .. self.v:tostring()
  return s
end

function Equation:substitute(id, v)
  local copy = self:clone()
  if not self.id_to_coeff:has(id) then
    return copy
  end
  local removed_coeff = copy.id_to_coeff:get(id)
  copy.id_to_coeff:remove(id)
  copy.v = copy.v - v * removed_coeff
  return copy
end

function Equation:scale(scalar)
  local copy = Equation.new(Map.new(), self.v * scalar)
  for k, v in pairs(self.id_to_coeff) do
    copy.id_to_coeff:add(k, v * scalar)
  end
  return copy
end

function Equation:add(other)
  local copy = Equation.new(self.id_to_coeff:clone(), self.v + other.v)
  for k, v in pairs(other.id_to_coeff) do
    if copy.id_to_coeff:has(k) then
      local new_coeff = copy.id_to_coeff:get(k) + v
      if new_coeff ~= 0 then
        copy.id_to_coeff:add(k, new_coeff)
      else
        copy.id_to_coeff:remove(k)
      end
    else
      copy.id_to_coeff:add(k, v)
    end
  end
  return copy
end

function Equation:merge(other, id)
  if not self.id_to_coeff:has(id) or not other.id_to_coeff:has(id) then
    return nil
  end
  local scalar_1 = self.id_to_coeff:get(id)
  local scalar_2 = -1 * other.id_to_coeff:get(id)
  local scaled_1 = self:scale(scalar_2)
  local scaled_2 = other:scale(scalar_1)
  return scaled_1:add(scaled_2)
end

function Equation:solve()
  if #self.id_to_coeff ~= 1 then
    return nil, nil
  end
  local id = self.id_to_coeff:keys()[1]
  local coeff = self.id_to_coeff:get(id)
  if self.v / coeff ~= self.v // coeff then
    return nil, nil -- Ignores all fractional results. Works on my input, not guaranteed for all inputs.
  end
  return id, self.v // coeff
end

local equations = List.new()
local solved_values = Map.new()
local unsolved_values = Set.new()

for line in io.lines("./in.txt") do
  local nums = List.new()
  for num_str in string.gmatch(line, "[-+]?%d+") do nums:append(tonumber(num_str, 10)) end
  local num_vec = nil
  if #nums == 2 then
    num_vec = Vec.new(nums[1], nums[2])
  end
  local ids = List.new()
  for id_str in string.gmatch(line, "[A-Z]+") do ids:append(id_str) end
  if #ids == 1 then
    equations:append(Equation.new(Map.new({[ids[1]] = 1}), num_vec))
  elseif #ids == 2 then
    equations:append(Equation.new(Map.new({[ids[1]] = 1, [ids[2]] = -1}), num_vec))
  elseif #ids == 3 then
    equations:append(Equation.new(Map.new({[ids[1]] = 2, [ids[2]] = -1, [ids[3]] = -1}), Vec.new(0, 0)))
  end
  for id in ids:iter() do
    unsolved_values:add(id)
  end
end

local update_equations = function()
  local new_equations = List.new()
  for eq in equations:iter() do
    local eq_solved_keys = eq.id_to_coeff:keys():filter(function(id) return solved_values:has(id) end)
    if #eq_solved_keys == 0 then
      new_equations:append(eq) -- solved nothing new
    elseif #eq_solved_keys == #eq.id_to_coeff then
      -- everything in the equation is solved, no longer useful, do not append
    else
      local new_eq = eq:clone()
      for key in eq_solved_keys:iter() do -- some new stuff was solved, need to update
        new_eq = new_eq:substitute(key, solved_values:get(key))
      end
      new_equations:append(new_eq)
    end
  end
  equations = new_equations
end

local solve_simple = function()
  local found_stuff = true
  while found_stuff do
    found_stuff = false
    for eq in equations:iter() do
      local id, solution = eq:solve()
      if id ~= nil and solution ~= nil then
        solved_values:add(id, solution)
        unsolved_values:remove(id)
        found_stuff = true
      end
    end
    if found_stuff then
      update_equations()
    end
  end
end


local solve_complex = function()
  solve_simple()
  local found_stuff = true
  while found_stuff do
    found_stuff = false
    local new_eqs = List.new()
    -- For all pairs of equations that overlap, merge them in all overlapping ways.
    for i = 1,#equations do
      for j = i + 1,#equations do
        local eq1 = equations[i]
        local eq2 = equations[j]
        if #eq1.id_to_coeff >= 2 and #eq2.id_to_coeff >= 2 then
          local id_overlap = Set.new(eq1.id_to_coeff:keys()):intersection(Set.new(eq2.id_to_coeff:keys()))
          if #id_overlap >= 1 then
            found_stuff = true
            for key in id_overlap:values():iter() do
              new_eqs:append(eq1:merge(eq2, key))
            end
          end
        end
      end
    end
    equations = equations .. new_eqs
    if found_stuff then
      solve_simple()
      update_equations()
      if solved_values:has("SHOVEL") and solved_values:has("X") then return end
    end
  end
end

solve_complex()

print("Part 1:", solved_values:get("SHOVEL"):tolist():join(","))
print("Part 2:", solved_values:get("X"):tolist():join(","))
