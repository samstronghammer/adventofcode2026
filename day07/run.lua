package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")
require("vector")

-- local edges = collect:new({})
local deltas = collect:new({})
local relationships = collect:new({})
for line in io.lines("./in.txt") do
  local nums = collect:new({})
  for num_str in string.gmatch(line, "[-+]?%d+") do nums:append(tonumber(num_str, 10)) end
  local num_vec = nil
  if #nums.table == 2 then
    num_vec = Vector(nums:get(1), nums:get(2))
  end
  local ids = collect:new({})
  for id_str in string.gmatch(line, "[A-Z]+") do ids:append(id_str) end
  local info = collect:new({})
  info:put("nums", num_vec)
  info:put("ids", ids)
  if not relationships:has(ids:get(1)) then relationships:put(ids:get(1), collect:new({})) end
  relationships:get(ids:get(1)):append(info)
  if #ids.table == 2 then
    local info2 = collect:new({})
    info2:put("nums", num_vec * -1)
    info2:put("ids", ids)
    if not relationships:has(ids:get(2)) then relationships:put(ids:get(2), collect:new({})) end
    relationships:get(ids:get(2)):append(info2)
  end
  if #ids.table == 3 then
    local info2 = collect:new({})
    info2:put("nums", nil)
    info2:put("ids", ids)
    if not relationships:has(ids:get(2)) then relationships:put(ids:get(2), collect:new({})) end
    relationships:get(ids:get(2)):append(info2)
    if not relationships:has(ids:get(3)) then relationships:put(ids:get(3), collect:new({})) end
    relationships:get(ids:get(3)):append(info2)
  end
end

local memo = collect:new({})
local processing = collect:new({})

Solve = function(id)
  -- print(id)
  if memo:has(id) then
    return memo:get(id)
  end
  if processing:has(id) then
    return "processing"
  end
  processing:put(id, true)

  -- print(relationships:get(id))
  local try_info = function(info)
    local ids = info:get("ids")
    local num_vec = info:get("nums")
    local ans = nil
    if #ids.table == 3 then
      local other_parts = collect:new({})
      local index = nil
      ids:each(function(k, v)
        if v == id then
          index = k
        else
          other_parts:append(Solve(v))
        end
      end)
      if other_parts:filter(function(k, v) return v == "processing" end):count() == 1 then
        -- print(other_parts, ids)
      end
      if other_parts:contains("processing") then return "processing" end
      if index == 2 or index == 3 then
        ans = other_parts:get(1) - (other_parts:get(2) - other_parts:get(1))
      elseif index == 1 then
        ans = (other_parts:get(1) + other_parts:get(2)) // 2
      end
    elseif #ids.table == 2 then
      local other_ans = Solve(ids:get(2))
      if other_ans == "processing" then return "processing" end
      ans = num_vec + other_ans
    elseif #ids.table == 1 then
      ans = num_vec
    end
    if ans == nil then
      error("invalid state")
    end
    memo:put(id, ans)
    return ans
  end

  local final_ans = nil
  relationships:get(id):each(function (_, info) 
    local ans = try_info(info)
    if ans ~= nil and ans ~= "processing" then
      final_ans = ans
      return false
    end
  end)

  processing:remove(id)
  if final_ans == nil then
    -- TODO maybe err?
    return "processing"
  end
  return final_ans
end




print(relationships:get("SHOVEL"))

-- Options:
-- 2 ids -> a between b, c
-- 1 ids -> a is b,c from d
-- 0 id -> a is at b,c



print("Part 1:", Solve("SHOVEL"):toString())
print("Part 2:", Solve("X"))
-- print("hi")
-- print(memo)
-- print(processing)
