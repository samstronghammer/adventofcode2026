
Set = {}
Set.mt = {
  __index = Set,
  __tostring = function (s) return s:tostring() end,
  __len = function (s) return s.size end,
  -- Add metamethod overrides here
}

function Set:has(value)
  return self.set_table[self.key_function(value)] ~= nil 
end

function Set:add(value)
  if not self:has(value) then
    self.size = self.size + 1
  end
  self.set_table[self.key_function(value)] = value
end

function Set:add_all(values)
  for k, v in pairs(values) do
    self:add(v)
  end
end

function Set:remove(value)
  if self:has(value) then
    self.set_table[self.key_function(value)] = nil 
    self.size = self.size - 1
  end
end

function Set:remove_all(values)
  for _, v in pairs(values) do
    self:remove(v)
  end
end

function Set:keys()
  local key_list = List.new()
  for k, _ in pairs(self.set_table) do
    key_list:append(k)
  end
  return key_list
end

function Set:values()
  local value_list = List.new()
  for _, v in pairs(self.set_table) do
    value_list:append(v)
  end
  return value_list
end

function Set:clone()
  return Set.new(self.set_table, self.key_function)
end

function Set:union(other)
  local new_set = self:clone()
  for v in other:values():iter() do
    new_set:add(v)
  end
  return new_set
end

function Set:intersection(other)
  local new_set = Set.empty(self.key_function)
  for v in self:values():iter() do
    if other:has(v) then
      new_set:add(v)
    end
  end
  return new_set
end

function Set:difference(other)
  local new_set = Set.empty(self.key_function)
  for v in self:values():iter() do
    if not other:has(v) then
      new_set:add(v)
    end
  end
  return new_set
end

function Set:equals(other)
  if self.size ~= other.size then return false end
  for v in self:values():iter() do
    if not other:has(v) then return false end
  end
  return true
end

function Set:tostring()
  local s = "{"
  local sep = ""
  for k in self:keys():iter() do
    s = s .. sep .. k
    sep = ", "
  end
  return s .. "}"
end

--- Creates a new set instance
function Set.new(initial_values, key_function)
  if key_function == nil then
    key_function = function (a) return tostring(a) end
  end
  local t = {set_table = {}, key_function = key_function, size = 0}
  setmetatable(t, Set.mt)
  t:add_all(initial_values or {})
  return t 
end

function Set.empty(key_function)
  return Set.new({}, key_function)
end

return Set
