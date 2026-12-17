MODULES = {}
local loaded = {}
local clock = 0
local function mkScript(folder, name)
  return { Name = name, Parent = setmetatable({}, { __index = function(_, k) return { __mod = folder .. "." .. k } end }) }
end
local realRequire = require
function require(x)
  local key = type(x) == "table" and x.__mod or x
  if loaded[key] == nil then
    local fn = MODULES[key]; assert(fn, "no module " .. tostring(key))
    local folder, name = string.match(key, "^(%w+)%.(%w+)$")
    loaded[key] = fn(mkScript(folder, name))
  end
  return loaded[key]
end
local function stubStore()
  local data = {}
  return {
    GetAsync = function(_, k) return data[k] end,
    SetAsync = function(_, k, v) data[k] = v end,
    UpdateAsync = function(_, k, f) data[k] = f(data[k]) end,
  }
end
local RS = { Shared = setmetatable({}, { __index = function(_, k) return { __mod = "Shared." .. k } end }) }
game = {
  GetService = function(_, n)
    if n == "ReplicatedStorage" then return RS end
    if n == "DataStoreService" then return { GetDataStore = stubStore, GetOrderedDataStore = stubStore } end
    if n == "Players" then return { GetPlayers = function() return {} end, PlayerAdded = { Connect = function() end }, PlayerRemoving = { Connect = function() end } } end
    return {}
  end,
  BindToClose = function() end,
}
local pendingDelays = {}
task = {
  wait = function(s) clock += (s or 0.03)
    local now = {}
    for i = #pendingDelays, 1, -1 do local d = pendingDelays[i]; if d.at <= clock then table.remove(pendingDelays, i); table.insert(now, d) end end
    for _, d in ipairs(now) do d.fn() end
  end,
  delay = function(s, fn) table.insert(pendingDelays, { at = clock + s, fn = fn }) end,
  spawn = function(fn, ...) fn(...) end,
}
local realOs = os
os = setmetatable({ clock = function() return clock end }, { __index = realOs })
local seed = 7
Random = { new = function()
  return {
    NextNumber = function() seed = (seed * 1103515245 + 12345) % 2147483648; return seed / 2147483648 end,
    NextInteger = function(self, a, b) return a + math.floor(self:NextNumber() * (b - a + 1)) end,
  }
end }
function warn(...) print("WARN", ...) end
Instance = { new = function() return { Fire = function() end, Event = { Connect = function() end } } end }
