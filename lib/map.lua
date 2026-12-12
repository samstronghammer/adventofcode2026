
Map = {}
Map.mt = {
  __index = Map,
  __tostring = function (s) return s:tostring() end,
  __len = Map.size,
  __pairs = function(t)
    return t:pairs(), t, nil
  end
  -- Add metamethod overrides here
}

function Map:has(key)
  return self.map_table[self.key_function(key)] ~= nil 
end

function Map:get(key)
  local entry = self.map_table[self.key_function(key)]
  return entry ~= nil and entry[2] or nil
end

function Map:add(key, value)
  if not self:has(key) then
    self.size = self.size + 1
  end
  self.map_table[self.key_function(key)] = {key, value} 
end

function Map:add_all(values)
  for k, v in pairs(values) do
    self:add(k, v)
  end
end

function Map:remove(key)
  if self:has(key) then
    self.map_table[self.key_function(key)] = nil 
    self.size = self.size - 1
  end
end

function Map:remove_all(keys)
  for _, v in pairs(keys) do
    self:remove(v)
  end
end

function Map:keys()
  local private_k = nil
  return function()
    private_k, entry = next(self.map_table, private_k)
    return entry ~= nil and entry[1] or nil
  end
end

function Map:values()
  local private_k = nil
  return function()
    private_k, entry = next(self.map_table, private_k)
    return entry ~= nil and entry[2] or nil
  end
end

function Map:pairs()
  local private_k = nil
  return function()
    private_k, entry = next(self.map_table, private_k)
    if entry == nil then
      return nil, nil
    else
      return entry[1], entry[2] 
    end
  end
end

function Map:clone()
  return Map.new(self.map_table, self.key_function)
end

function Map:union(other)
  local new_map = self:clone()
  for k in other:keys() do
    new_map:add(k, other:get(k))
  end
  return new_map
end

function Map:intersection(other)
  local new_map = Map.empty(self.key_function)
  for k in self:keys() do
    if other:has(k) then
      new_map:add(k, self:get(k))
    end
  end
  return new_map
end

function Map:difference(other)
  local new_map = Map.empty(self.key_function)
  for k in self:keys() do
    if not other:has(k) then
      new_map:add(k, self:get(k))
    end
  end
  return new_map
end

function Map:equals(other)
  if self.size ~= other.size then return false end
  for k in self:keys() do
    if not other:has(k) then return false end
    if self:get(k) ~= other:get(k) then return false end
  end
  return true
end

function Map:tostring()
  local s = "{"
  local sep = ""
  for k in self:keys() do
    v = self:get(k)
    s = s .. sep .. k .. ": " .. tostring(v)
    sep = ", "
  end
  return s .. "}"
end

function Map:size()
  return self.size
end

--- Creates a new map instance
function Map.new(initial_values, key_function)
  if key_function == nil then
    key_function = function (a) return a end
  end
  local t = {map_table = {}, key_function = key_function, size = 0}
  setmetatable(t, Map.mt)
  t:add_all(initial_values)
  return t 
end

function Map.empty(key_function)
  return Map.new({}, key_function)
end

local test = function()
  local expect_equal = function(a, b, message)
    if a ~= b then
      error(message)
    end
  end
  local s1 = Map.new({}, function (v) return v.hash end)
  s1:add({hash = "a"}, 3)
  s1:add({hash = "b"}, 4)
  expect_equal(s1.size, 2, "add size wrong")
  expect_equal(s1:has({other = "other", hash = "a"}), true, "missing a")
  expect_equal(s1:has({other = "other", hash = "b"}), true, "missing b")
  expect_equal(s1:has({other = "other", hash = "c"}), false, "has c")
  s1:add({hash = "c"}, 5)
  expect_equal(s1.size, 3, "add size wrong")
  expect_equal(s1:has({other = "other", hash = "c"}), true, "missing c")
  s1:remove_all({{hash = "a"}, {hash = "b"}, {hash = "c"}})
  expect_equal(s1.size, 0, "remove_all size wrong")

  -- TODO more tests: tostring, keys, values, etc.

  print("Map Test Passed")
end

-- test()

return Map
