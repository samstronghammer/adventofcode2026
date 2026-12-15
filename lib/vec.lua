
require("list")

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
Vec.RC.ADJ4 = List.new(Vec.RC.UP, Vec.RC.LEFT, Vec.RC.RIGHT, Vec.RC.DOWN)

Vec.XY = {}
Vec.XY.UP = Vec.new(0, 1)
Vec.XY.DOWN = Vec.new(0, -1)
Vec.XY.LEFT = Vec.new(-1, 0)
Vec.XY.RIGHT = Vec.new(1, 0)
Vec.XY.ADJ4 = List.new(Vec.XY.UP, Vec.XY.LEFT, Vec.XY.RIGHT, Vec.XY.DOWN)

function Vec:clone()
  return Vec.new(table.unpack(self.magnitudes))
end

function Vec:up() return self + Vec[self.mode]["UP"] end
function Vec:left() return self + Vec[self.mode]["LEFT"] end
function Vec:right() return self + Vec[self.mode]["RIGHT"] end
function Vec:down() return self + Vec[self.mode]["DOWN"] end

function Vec:adj4()
  return Vec[self.mode].ADJ4:map(function(dir) return self + dir end)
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

function Vec:tolist()
  return List.new(table.unpack(self.magnitudes))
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

return Vec
