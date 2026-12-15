package.path = "../lib/?.lua;" .. package.path

require("map")
require("list")

local acc = 2026
local line_toks = List.new()

for line in io.lines("./in.txt") do
  local toks = List.new()
  for tok in string.gmatch(line, "%S+") do
    toks:append(tok)
  end
  line_toks:append(toks)
  local has_if = toks[6] == "if"
  local do_thing = true
  if has_if then
    local val = tonumber(toks[9])
    if (toks[8] == "<" and acc >= val) or (toks[8] == ">" and acc <= val) then
      do_thing = false
    end
  end
  if do_thing then
    if toks[3] == "acc" then
      acc = acc + tonumber(toks[5])
    else
      acc = tonumber(toks[3]) - acc
    end
  end
end

local contains = function(r1, n)
  return n >= r1:get("min") and n <= r1:get("max")
end

local overlap = function(r1, r2)
  if r2:get("min") < r1:get("min") then error("wrong order") end
  return contains(r1, r2:get("min"))
end

merge_ranges = function(r1, r2)
  if r2:get("min") < r1:get("min") then error("wrong order") end
  if r2:get("min") == r1:get("min") and r2:get("max") < r1:get("max") then 
    return merge_ranges(r2, r1)
  end
  if not overlap(r1, r2) then
    return nil
  end
  local new_ranges = List.new()
  if r1:get("min") == r2:get("min") then
    new_ranges:append(Map.new({
      min = r1:get("min"), 
      max = r1:get("max"), 
      count = r1:get("count") + r2:get("count")
    }))
    if r1:get("max") ~= r2:get("max") then
      new_ranges:append(Map.new({
        min = r1:get("max") + 1, 
        max = r2:get("max"), 
        count = r2:get("count")
      }))
    end
  else
    new_ranges:append(Map.new({
      min = r1:get("min"), 
      max = r2:get("min") - 1, 
      count = r1:get("count")
    }))
    new_ranges = new_ranges .. merge_ranges(
      Map.new({
        min = r2:get("min"), 
        max = r1:get("max"), 
        count = r1:get("count")
      }),
      r2
    )
  end
  return new_ranges
end

-- {min = num, max = num, count = num}
local ranges = List.new()
ranges:append(Map.new({min = -math.huge, max = math.huge, count = 1}))
for toks in line_toks:iter() do
  local has_if = toks[6] == "if"
  local apply = function(n)
    if toks[3] == "acc" then
      return n + tonumber(toks[5])
    else
      return tonumber(toks[3]) - n 
    end
  end
  local apply_to_range = function(range) 
    local end1 = apply(range:get("min"))
    local end2 = apply(range:get("max"))
    return Map.new({min = math.min(end1, end2), max = math.max(end1, end2), count = range:get("count")})
  end
  local affected = function(n)
    if not has_if then return false end
    local val = tonumber(toks[9])
    if (toks[8] == "<" and n >= val) or (toks[8] == ">" and n <= val) then
      return false
    end
    return true
  end

  local new_ranges = List.new()
  for range in ranges:iter() do
    if has_if then
      local end1_affected = affected(range:get("min"))
      local end2_affected = affected(range:get("max"))
      if not end1_affected and not end2_affected then
        new_ranges:append(range) -- not affected
      elseif end1_affected and end2_affected then
        new_ranges:append(apply_to_range(range)) -- entirely affected
      elseif end1_affected then
        -- split! lower half mapped, upper half still
        local lower_range = Map.new({min = range:get("min"), max = tonumber(toks[9]) - 1, count = range:get("count")})
        new_ranges:append(apply_to_range(lower_range))
        local upper_range = Map.new({min = tonumber(toks[9]), max = range:get("max"), count = range:get("count")})
        new_ranges:append(upper_range)
      else
        -- split! upper half mapped, lower half still
        local lower_range = Map.new({min = range:get("min"), max = tonumber(toks[9]), count = range:get("count")})
        new_ranges:append(lower_range)
        local upper_range = Map.new({min = tonumber(toks[9]) + 1, max = range:get("max"), count = range:get("count")})
        new_ranges:append(apply_to_range(upper_range))
      end
    else 
      new_ranges:append(apply_to_range(range))
    end
  end
  -- merge new ranges next.
  local working = true
  while working do
    working = false
    new_ranges:sort(function(r1, r2) 
      return r1:get("min") < r2:get("min") 
    end)
    local new_new_ranges = List.new()
    local i = 1
    while i <= #new_ranges do
      local r1 = new_ranges[i]
      local r2 = new_ranges[i + 1]
      local merge_result = nil
      if i < #new_ranges then
        merge_result = merge_ranges(r1, r2)
      end
      if merge_result == nil then
        i = i + 1
        new_new_ranges:append(r1)
      else
        i = i + 2
        new_new_ranges = new_new_ranges .. merge_result
      end
    end
    new_ranges = new_new_ranges
  end
  ranges = new_ranges
end

print("Part 1:", acc)
local p2ans = 0
for range in ranges:iter() do
  if 2026 >= range:get("min") and 2026 <= range:get("max") then
    p2ans = p2ans + range:get("count")
  end
end
print("Part 2:", p2ans)
