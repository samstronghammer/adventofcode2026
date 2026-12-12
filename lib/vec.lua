
Vec = {}

Vec.mt = {
  __index = function (table, key)
    if type(key) == "number" then
      return table.magnitudes[key]
    end
    return Vec[key]
  end,
  __tostring = function (v) return v:tostring() end,
  __len = function (v) return v:size() end,
  __unm = function(a)
    return a * -1
  end,
  __add = function(v1, v2) 
    return join(v1, v2, function(a, b) return a + b end)
  end,
  __sub = function(v1, v2) 
    return join(v1, v2, function(a, b) return a - b end)
  end,
  __mul = function(v1, v2) 
    return join(v1, v2, function(a, b) return a * b end)
  end,
  __div = function(v1, v2) 
    return join(v1, v2, function(a, b) return a / b end)
  end,
  __idiv = function(v1, v2) 
    return join(v1, v2, function(a, b) return a // b end)
  end,
  __mod = function(v1, v2) 
    return join(v1, v2, function(a, b) return a % b end)
  end,
  __pow = function(v1, v2) 
    return join(v1, v2, function(a, b) return a ^ b end)
  end,
  __eq = function(v1, v2)
    if #v1 ~= #v2 then return false end
    for i = 1,#v1 do
      if v1[i] ~= v2[i] then return false end
    end
    return true
  end,
}

Vec.MODE = "RC"

function Vec.new(...)
  local v = {magnitudes = {...}, mode = Vec.MODE}
  setmetatable(v, Vec.mt)
  return v 
end

Vec.RC = {}
Vec.RC.UP = Vec.new(-1, 0)
Vec.RC.DOWN = Vec.new(1, 0)
Vec.RC.LEFT = Vec.new(0, -1)
Vec.RC.RIGHT = Vec.new(0, 1)

Vec.XY = {}
Vec.XY.UP = Vec.new(0, 1)
Vec.XY.DOWN = Vec.new(0, -1)
Vec.XY.LEFT = Vec.new(-1, 0)
Vec.XY.RIGHT = Vec.new(1, 0)

function Vec:clone()
  return Vec.new(table.unpack(self.magnitudes))
end

function Vec:up() return self + Vec[self.mode]["UP"] end
function Vec:left() return self + Vec[self.mode]["LEFT"] end
function Vec:right() return self + Vec[self.mode]["RIGHT"] end
function Vec:down() return self + Vec[self.mode]["DOWN"] end

function Vec:adj4()
  return {self:up(), self:left(), self:right(), self:down()}
end

function Vec:map(f)
  local solved = {}
  for i = 1,#self do
    solved[i] = f(self[i], i)
  end
  return Vec.new(table.unpack(solved)) 
end

function join(v1, n_or_v2, f) 
  if type(n_or_v2) == "number" then return join(v1, Vec.init(n_or_v2, #v1), f) end
  if #v1 ~= #n_or_v2 then error("mismatched lengths: " .. v1:tostring() .. " and " .. n_or_v2:tostring()) end
  return v1:map(function(v_num, index) 
    return f(v_num, n_or_v2[index])
  end)
end

function Vec:tostring()
  local s = "("
  local sep = ""
  for _, v in pairs(self.magnitudes) do
    s = s .. sep .. tostring(v)
    sep = ", "
  end
  return s .. ")"
end

function Vec:size()
  return #self.magnitudes
end

function Vec.init(val, copies)
  local t = {}
  for i = 1,copies do
    t[i] = val
  end
  return Vec.new(table.unpack(t))
end

function Vec.zeroes(n)
  return Vec.init(0, n)
end

--- Creates a new vec instance

local test = function()
  local expect_equal = function(a, b, message)
    if a ~= b then
      error(message)
    end
  end
  local v1 = Vec.new(5, 3, 2)
  expect_equal(#v1, 3, "length")
  expect_equal(v1[1], 5, "p1")
  expect_equal(v1[2], 3, "p2")
  expect_equal(v1[3], 2, "p3")
  expect_equal(v1[4], nil, "p4")
  local v2 = Vec.zeroes(5)
  expect_equal(v2[1], 0, "p1-2")
  expect_equal(v2[5], 0, "p5-2")
  expect_equal(v1, Vec.new(5, 3, 2):clone(), "=v")
  expect_equal(v1 * 2, Vec.new(10, 6, 4), "*n")
  expect_equal(v1 * v1, Vec.new(25, 9, 4), "*v")
  expect_equal(-v1, Vec.new(-5, -3, -2), "-")
  expect_equal(v1 + 2, Vec.new(7, 5, 4), "+n")
  expect_equal(v1 + v1, Vec.new(10, 6, 4), "+v")
  expect_equal(v1 / 2, Vec.new(2.5, 1.5, 1), "/n")
  expect_equal(v1 / v1, Vec.new(1, 1, 1), "/v")
  expect_equal(v1 // 2, Vec.new(2, 1, 1), "//n")
  expect_equal(v1 // v1, Vec.new(1, 1, 1), "//v")
  -- TODO more tests
  print("Vec Test Passed")
end

-- test()

return Vec
