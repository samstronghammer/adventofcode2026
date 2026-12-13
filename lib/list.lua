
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
  for val in other:values() do
    ret:append(val)
  end
end

function List:map(fn)
  local mapped = List.new()
  for i = 1,#self do
    mapped[i] = fn(self[i])
  end
  return mapped
end

function List:join(delimeter)
  return table.concat(self:map(function(v) return tostring(v) end), delimeter or ' ')
end

function List.new(...)
  local t = {_values = {...}}
  setmetatable(t, List.mt)
  return t
end

return List 
