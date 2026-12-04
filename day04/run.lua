package.path = "../lib/?.lua;" .. package.path

local collect = require("collections")

local calc_barcode_cost = function(code_list)
  for i = 1,#code_list.table do -- i is length of instruction needed
    local works = true
    for j = 1,i do -- j is which offset group of characters is being validated
      local c = nil
      for curr_index = j,#code_list.table,i do
        local v = code_list:get(curr_index)
        if v ~= "?" then
          if c == nil or c == v then
            c = v
          else
            works = false
            break
          end
        end
      end
      if not works then break end
    end
    if works then return i end
  end
  error("No valid length, should not happen")
end

local total = 0
local entire_barcode = collect:new({})
for line in io.lines("./in.txt") do
  local barcode = collect:new({})
  for c in line:gmatch "." do
    barcode:append(c)
    entire_barcode:append(c)
  end
  total = total + calc_barcode_cost(barcode)
end

print("Part 1:", total)
print("Part 2:", calc_barcode_cost(entire_barcode))
