
Tuple = {}

Tuple.mt = {
  __index = Tuple,
  __tostring = function (p) return p:tostring() end,
  __len = function (p) return p.size end,
  __eq = function(v1, v2)
    if #v1 ~= #v2 then return false end
    for i = 1,#v1 do
      if v1[i] ~= v2[i] then return false end
    end
    return true
  end,
  -- Add metamethod overrides here
}

function Tuple:tostring()
  local s = "("
  local sep = ""
  for _, v in pairs(self.values) do
    s = s .. sep .. tostring(v)
    sep = ", "
  end
  return s .. ")"
end

function Tuple:size()
  return #self.values
end

function Tuple.new(...)
  local t = {values = {...}}
  setmetatable(t, Tuple.mt)
  return t
end

return Tuple 
