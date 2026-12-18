
local NOW = 0
local timers = {}
local function schedule(t, co, ...) table.insert(timers, { t = t, co = co, args = table.pack(...) }) end
local function resume(co, ...) local ok, err = coroutine.resume(co, ...) if not ok then error(debug.traceback(co, tostring(err)), 0) end end
task = {
	spawn = function(f, ...) local co = coroutine.create(f); resume(co, ...); return co end,
	defer = function(f, ...) local co = coroutine.create(f); schedule(NOW, co, ...); return co end,
	delay = function(d, f, ...) local co = coroutine.create(f); schedule(NOW + (d or 0), co, ...); return co end,
	wait = function(d) local co = coroutine.running(); schedule(NOW + math.max(d or 0.03, 0.03), co); coroutine.yield(); return d end,
}
function STEP(untilT)
	while true do
		table.sort(timers, function(a, b) return a.t < b.t end)
		local nxt = timers[1]
		if not nxt or nxt.t > untilT then break end
		table.remove(timers, 1)
		NOW = nxt.t
		if coroutine.status(nxt.co) == "suspended" then resume(nxt.co, table.unpack(nxt.args, 1, nxt.args.n)) end
	end
	NOW = untilT
end
os = setmetatable({ clock = function() return NOW end }, { __index = os })
MODULES["Server.ChairFx"] = function() return { paint = function() end } end
local themes = {}
for _, n in ipairs(THEME_NAMES) do table.insert(themes, require("Q." .. n)) end
local bank = require("Shared.QuestionBank").new(themes)
local PlayerData = require("Server.PlayerData")
local function signal() local s = { fns = {} } function s:Connect(f) table.insert(self.fns, f) end function s:Fire(...) for _, f in ipairs(self.fns) do f(...) end end return s end
local charToPlayer = {}
local function newSeat(i, team)
	local seat = { Name = "Seat" .. i, Occupant = nil, Disabled = false, attrs = { Team = team }, sig = signal() }
	function seat:IsA(c) return c == "Seat" end
	function seat:GetAttribute(k) return self.attrs[k] end
	function seat:SetAttribute(k, v) self.attrs[k] = v end
	function seat:GetPropertyChangedSignal() return self.sig end
	function seat:FindFirstChild() return nil end
	return seat
end
local function newModel(mode, needed, n)
	local m = { attrs = { Mode = mode, Needed = needed }, kids = {} }
	for i = 1, n do table.insert(m.kids, newSeat(i, i)) end
	function m:GetChildren() return self.kids end
	function m:GetAttribute(k) return self.attrs[k] end
	function m:SetAttribute(k, v) self.attrs[k] = v end
	return m
end
local duel = newModel("duel", 2, 2)
local folder = { GetChildren = function() return { duel } end }
local log = {}
local A = { UserId = 1, DisplayName = "Ana", LocaleId = "pt-br", Parent = true }
A.FindFirstChild = function() return { Wins = {}, Streak = {}, Coins = {} } end
PlayerData.load(A)
local humA = { Parent = "charA", Sit = true }
charToPlayer.charA = A
-- Players mock with GetPlayerFromCharacter
local oldGS = game.GetService
game.GetService = function(self, n)
	if n == "Players" then return { GetPlayerFromCharacter = function(_, c) return charToPlayer[c] end, PlayerRemoving = { Connect = function() end }, GetPlayers = function() return { A } end } end
	return oldGS(self, n)
end
MODULES["Server.Tables"] = MODULES["Server.Tables"] -- reload with new Players
local Tables = require("Server.Tables")
Tables.init(folder, {
	bank = bank, send = function(p, ev, data) table.insert(log, ev) if ev == "postMatch" then print("postMatch", data.readyCount, data.total) end end,
	languageOf = function() return "pt" end, recentQuestions = { list = {}, set = {} },
	chairOf = function() return nil end, badgeOf = function() return nil end, themesOf = function() return { "general" } end,
})
-- Ana senta
duel.kids[1].Occupant = humA
duel.kids[1].sig:Fire()
print("depois de sentar:", table.concat(log, ","))
STEP(30)
STEP(400)
print("estado:", duel.attrs.State, "eventos:", #log)
local seen = {}
for _, e in ipairs(log) do seen[e] = (seen[e] or 0) + 1 end
for k, v in pairs(seen) do print(" ", k, v) end

Tables.setReady(A)
STEP(420)
print("depois do pronto:", duel.attrs.State)
