package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")

local line = io.lines("./in.txt")()

local append = function(a, b) return a * 10 + b end
local mult = function(a, b) return a * b end
local div = function(a, b) return a // b end
local replace = function(a, b, c) return tonumber(string.gsub(tostring(a), tostring(b), tostring(c)), 10) end
local octal = function(a) return tonumber(string.format("%o", a)) end
local bksp = function(a) return a // 10 end

local operators = collect:new({})

for tok in string.gmatch(line, "[^ %[%]]+") do
  local calc_new_func = function()
    if tok == "oct" then
      return octal
    elseif tok == "bksp" then
      return bksp
    else
      local nums = collect:new({})
      for num_str in string.gmatch(tok, "%d+") do nums:append(tonumber(num_str, 10)) end
      if #nums.table == 2 then
        return function(a) return replace(a, nums:get(1), nums:get(2)) end
      elseif #nums.table == 1 then
        local first_char = string.sub(tok, 1, 1)
        if first_char == "*" then
          return function(a) return mult(a, nums:get(1)) end
        elseif first_char == "/" then
          return function(a) return div(a, nums:get(1)) end
        else
          return function(a) return append(a, nums:get(1)) end
        end
      else
        error("Invalid string")
      end
    end
  end
  operators:append(calc_new_func())
end

local reachable = collect:new({})
local frontier = collect:new({[0] = true})
local p1 = nil
for i = 1,9999 do
  local new_frontier = collect:new({})
  frontier:each(function(start_num, _)
    reachable:set(start_num, true)
    operators:each(function(_, op) 
      local result = op(start_num)
      if result <= 9999 and not reachable:has(result) and not frontier:has(result) then
        new_frontier:set(result, true)
      end
    end)
  end)
  if new_frontier:count() == 0 then
    break
  end
  frontier = new_frontier
  if i == 4 then
    p1 = reachable:keys():sum()
  end
end

print("Part 1:", p1)
print("Part 2:", reachable:keys():sum())
