
List = {}

List.mt = {
  __index = function (table, key)
    if type(key) == "number" then
      return table._values[key]
    end
    return List[key]
  end,
  __newindex = function (table, key, value)
    if type(key) == "number" then
      table._values[key] = value
      return
    end
    error("can only update nummerical indices")
  end,
  __tostring = function (p) return p:tostring() end,
  __len = function (p) return p:size() end,
  __eq = function(v1, v2)
    if #v1 ~= #v2 then return false end
    for i = 1,#v1 do
      if v1[i] ~= v2[i] then return false end
    end
    return true
  end,
  __concat = function(a, b) return a:concat(b) end,
  __pairs = function(t) return t:pairs() end,
  -- Add metamethod overrides here
}

function List:clone()
  return List.new(table.unpack(self._values))
end

function List:tostring()
  return "[" .. self:join(", ") .. "]"
end

function List:size()
  return #self._values
end

function List:pairs()
  local k, v = nil, nil
  return function()
    k, v = next(self._values, k)
    return k, v
  end
end

function List:has(other_v)
  for v in self:iter() do
    if v == other_v then
      return true
    end
  end
  return false
end

function List:all(fn)
  for v in self:iter() do
    if not fn(v) then
      return false
    end
  end
  return true
end

function List:sort(fn)
  table.sort(self._values, fn)
end

function List:append(val)
  table.insert(self._values, val)
end

function List:remove_at(index)
  return table.remove(self._values, index)
end

function List:iter()
  local k, v = nil, nil
  return function()
    k, v = next(self._values, k)
    return v
  end
end

function List:concat(other)
  local ret = self:clone()
  for val in other:iter() do
    ret:append(val)
  end
  return ret
end

function List:map(fn)
  local mapped = List.new()
  for i = 1,#self do
    mapped[i] = fn(self[i])
  end
  return mapped
end

function List:filter(fn)
  local filtered = List.new()
  for i = 1,#self do
    if fn(self[i]) then
      filtered:append(self[i])
    end
  end
  return filtered
end

-- fn(x, acc)
function List:reduce(fn, initial_acc)
  local acc = initial_acc
  for v in self:iter() do
    acc = fn(v, acc)
  end
  return acc
end

function List:sum()
  return self:reduce(function(x, acc) return x + acc end, 0)
end

function List:join(delimeter)
  return table.concat(self:map(function(v) return tostring(v) end), delimeter or ' ')
end

function List:reverse()
  local reversed = List.new()
  for i = #self,1,-1 do
    reversed:append(self[i])
  end
  return reversed
end

function List.new(...)
  local t = {_values = {...}}
  setmetatable(t, List.mt)
  return t
end

return List
