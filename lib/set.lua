
Set = {}
Set.mt = {
  __index = Set,
  __tostring = function (s) return s:tostring() end,
  __len = Set.size,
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
  local k = nil
  return function()
    k, _ = next(self.set_table, k)
    return k
  end
end

function Set:values()
  local k, v = nil, nil
  return function()
    k, v = next(self.set_table, k)
    return v
  end
end

function Set:clone()
  return Set.new(self.set_table, self.key_function)
end

function Set:union(other)
  local new_set = self:clone()
  for v in other:values() do
    new_set:add(v)
  end
  return new_set
end

function Set:intersection(other)
  local new_set = Set.empty(self.key_function)
  for v in self:values() do
    if other:has(v) then
      new_set:add(v)
    end
  end
  return new_set
end

function Set:difference(other)
  local new_set = Set.empty(self.key_function)
  for v in self:values() do
    if not other:has(v) then
      new_set:add(v)
    end
  end
  return new_set
end

function Set:equals(other)
  if self.size ~= other.size then return false end
  for v in self:values() do
    if not other:has(v) then return false end
  end
  return true
end

function Set:tostring()
  local s = "{"
  local sep = ""
  for k in self:keys() do
    s = s .. sep .. k
    sep = ", "
  end
  return s .. "}"
end

function Set:size()
  return self.size
end

--- Creates a new set instance
function Set.new(initial_values, key_function)
  if key_function == nil then
    key_function = function (a) return a end
  end
  local t = {set_table = {}, key_function = key_function, size = 0}
  setmetatable(t, Set.mt)
  t:add_all(initial_values)
  return t 
end

function Set.empty(key_function)
  return Set.new({}, key_function)
end

local test = function()
  local expect_equal = function(a, b, message)
    if a ~= b then
      error(message)
    end
  end
  local s1 = Set.new({{hash = "a"}, {hash = "b"}}, function(v) return v.hash end)
  expect_equal(s1.size, 2, "add_all size wrong")
  expect_equal(s1:has({other = "other", hash = "a"}), true, "missing a")
  expect_equal(s1:has({other = "other", hash = "b"}), true, "missing b")
  expect_equal(s1:has({other = "other", hash = "c"}), false, "has c")
  s1:add({hash = "c"})
  expect_equal(s1.size, 3, "add size wrong")
  expect_equal(s1:has({other = "other", hash = "c"}), true, "missing c")
  s1:remove_all({{hash = "a"}, {hash = "b"}, {hash = "c"}})
  expect_equal(s1.size, 0, "remove_all size wrong")


  local s2 = Set.new({{hash = "a"}, {hash = "b"}}, function(v) return v.hash end)
  local s3 = Set.new({{hash = "b"}, {hash = "c"}, {hash = "d"}}, function(v) return v.hash end)
  local s4 = s2:union(s3)
  print(s4)
  expect_equal(s4.size, 4, "union failed")
  local s5 = s2:intersection(s3)
  print(s5)
  expect_equal(s5.size, 1, "intersection failed")
  -- TODO more tests: tostring, keys, values, etc.

  print("Set Test Passed")
end

-- test()

return Set
