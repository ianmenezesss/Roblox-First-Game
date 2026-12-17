-- Mesas físicas: sentar numa cadeira entra na mesa. Quando a mesa enche (ou depois de
-- um tempo, completando com bots), começa a partida ali mesmo. Levantar no meio da
-- partida conta como desistência.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Bots = require(script.Parent.Bots)
local Match = require(script.Parent.Match)
local ChairFx = require(script.Parent.ChairFx)

local Tables = {}

local COUNTDOWN = 4
local states = {} -- [model] = state
local matchOfPlayer = {} -- [player] = Match

local deps -- preenchido em init

local function seatsOf(model)
	local seats = {}
	for _, child in ipairs(model:GetChildren()) do
		if child:IsA("Seat") then
			table.insert(seats, child)
		end
	end
	table.sort(seats, function(a, b)
		return tonumber(a.Name:match("%d+")) < tonumber(b.Name:match("%d+"))
	end)
	return seats
end

local function playerOnSeat(seat)
	local humanoid = seat.Occupant
	if humanoid then
		return Players:GetPlayerFromCharacter(humanoid.Parent), humanoid
	end
	return nil
end

local function paintSeat(seat, player)
	ChairFx.paint(seat, player and deps.chairOf(player) or nil)
end

local function occupants(state)
	local list = {}
	for _, seat in ipairs(state.seats) do
		local player = state.occupants[seat]
		if player then
			table.insert(list, { seat = seat, player = player })
		end
	end
	return list
end

local function updateAttributes(state)
	local model = state.model
	local list = occupants(state)
	local names = {}
	for _, o in ipairs(list) do
		table.insert(names, o.player.DisplayName)
	end
	if state.match then
		for _, p in ipairs(state.match.participants) do
			if p.isBot then
				table.insert(names, p.name)
			end
		end
	end
	model:SetAttribute("Count", #list)
	model:SetAttribute("Names", table.concat(names, ", "))
end

local function unseatAll(state)
	for _, seat in ipairs(state.seats) do
		local _, humanoid = playerOnSeat(seat)
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then
			weld:Destroy()
		end
		if humanoid then
			humanoid.Sit = false
			humanoid.Jump = true
		end
	end
end

local function finishTable(state)
	for _, o in ipairs(occupants(state)) do
		matchOfPlayer[o.player] = nil
	end
	if state.match then
		for player, m in pairs(matchOfPlayer) do
			if m == state.match then
				matchOfPlayer[player] = nil
			end
		end
	end
	state.match = nil
	state.counting = true -- bloqueia novo início enquanto o resultado aparece
	state.model:SetAttribute("State", "waiting")
	state.model:SetAttribute("Round", 0)
	state.model:SetAttribute("Countdown", 0)
	task.wait(3) -- deixa o resultado na tela antes de levantar
	unseatAll(state)
	for _, seat in ipairs(state.seats) do
		seat.Disabled = false
	end
	state.counting = false
	state.waitingSince = (#occupants(state) > 0) and os.clock() or nil
	updateAttributes(state)
end

local function startMatch(state, allowBots)
	local mode = state.mode
	local list = occupants(state)
	if #list == 0 then
		return false
	end
	local participants = {}
	local botIndex = 0
	if mode.bots then
		-- treino: 1 jogador + bots
		table.insert(participants, { player = list[1].player, name = list[1].player.DisplayName, isBot = false, team = 1, badge = deps.badgeOf(list[1].player) })
		for team = 2, mode.teams * mode.teamSize do
			botIndex += 1
			table.insert(participants, { name = Bots.makeName(botIndex), isBot = true, team = team })
		end
	else
		for _, seat in ipairs(state.seats) do
			local player = state.occupants[seat]
			local team = seat:GetAttribute("Team") or 1
			if player then
				table.insert(participants, { player = player, name = player.DisplayName, isBot = false, team = team, badge = deps.badgeOf(player) })
			elseif allowBots then
				botIndex += 1
				table.insert(participants, { name = Bots.makeName(botIndex), isBot = true, team = team })
			end
		end
	end

	-- votação de temas: os mais escolhidos por quem está na mesa
	local votes, best = {}, 0
	for _, o in ipairs(list) do
		for _, id in ipairs(deps.themesOf(o.player)) do
			votes[id] = (votes[id] or 0) + 1
			best = math.max(best, votes[id])
		end
	end
	local themes = {}
	for id, n in pairs(votes) do
		if n == best then
			table.insert(themes, id)
		end
	end
	if #themes == 0 or table.find(themes, "general") then
		themes = { "general" }
	end

	for _, seat in ipairs(state.seats) do
		if not state.occupants[seat] then
			seat.Disabled = true -- ninguém entra no meio da partida
		end
	end

	local match
	match = Match.new({
		bank = deps.bank,
		send = deps.send,
		languageOf = deps.languageOf,
		recentQuestions = deps.recentQuestions,
		onRound = function(round, total)
			state.model:SetAttribute("Round", round)
			state.model:SetAttribute("TotalRounds", total)
		end,
	}, state.modeId, participants, themes)
	state.match = match
	for _, o in ipairs(list) do
		matchOfPlayer[o.player] = match
	end
	state.model:SetAttribute("State", "playing")
	updateAttributes(state)

	task.spawn(function()
		local ok, err = pcall(function()
			match:run()
		end)
		if not ok then
			warn("[NinguemDisse] erro na partida: " .. tostring(err))
			for _, p in ipairs(match:humans()) do
				deps.send(p.player, "aborted", {})
			end
		end
		finishTable(state)
	end)
	return true
end

local function tryStart(state, allowBots)
	if state.match or state.counting then
		return
	end
	state.counting = true
	state.model:SetAttribute("State", "countdown")
	for i = COUNTDOWN, 1, -1 do
		state.model:SetAttribute("Countdown", i)
		task.wait(1)
		local count = #occupants(state)
		local enough = count >= state.needed or (allowBots and count > 0)
		if not enough then
			state.counting = false
			state.model:SetAttribute("State", "waiting")
			state.model:SetAttribute("Countdown", 0)
			return
		end
	end
	state.model:SetAttribute("Countdown", 0)
	state.counting = false
	if not startMatch(state, allowBots) then
		state.model:SetAttribute("State", "waiting")
	end
end

local function onSeatChanged(state, seat)
	local player = playerOnSeat(seat)
	local previous = state.occupants[seat]
	if previous == player then
		return
	end
	if previous then
		state.occupants[seat] = nil
		paintSeat(seat, nil)
		if state.match then
			state.match:playerLeft(previous)
			matchOfPlayer[previous] = nil
			deps.send(previous, "leftTable", {})
		end
	end
	if player then
		if deps.onSeated then
			deps.onSeated(player)
		end
		state.occupants[seat] = player
		paintSeat(seat, player)
		deps.send(player, "seated", { mode = state.modeId })
	end
	local count = #occupants(state)
	if count == 0 then
		state.waitingSince = nil
	elseif not state.waitingSince then
		state.waitingSince = os.clock()
	end
	updateAttributes(state)
	if not state.match then
		if count >= state.needed or (state.mode.bots and count >= 1) then
			task.spawn(tryStart, state, state.mode.bots == true)
		end
	end
end

-- Botão "Jogar com bots" do painel da mesa: começa já, completando com bots
function Tables.playWithBots(player)
	for _, state in pairs(states) do
		for _, p in pairs(state.occupants) do
			if p == player then
				if not state.match and not state.counting then
					task.spawn(tryStart, state, true)
					return true
				end
				return false
			end
		end
	end
	return false
end

function Tables.matchOf(player)
	return matchOfPlayer[player]
end

function Tables.init(folder, dependencies)
	deps = dependencies
	for _, model in ipairs(folder:GetChildren()) do
		local modeId = model:GetAttribute("Mode")
		local mode = Config.MODES[modeId]
		-- mesas da Arena Ranqueada são controladas pelo RankedService
		if mode and not model:GetAttribute("Ranked") and not mode.rankedQueue then
			local state = {
				model = model,
				modeId = modeId,
				mode = mode,
				seats = seatsOf(model),
				occupants = {},
				needed = model:GetAttribute("Needed"),
			}
			states[model] = state
			for _, seat in ipairs(state.seats) do
				seat:GetPropertyChangedSignal("Occupant"):Connect(function()
					onSeatChanged(state, seat)
				end)
			end
		end
	end

	-- bots completam a mesa depois de um tempo esperando
	task.spawn(function()
		while true do
			task.wait(1)
			for _, state in pairs(states) do
				if not state.match and not state.counting and state.waitingSince then
					local left = Config.QUEUE_BOT_FILL_AFTER - (os.clock() - state.waitingSince)
					state.model:SetAttribute("BotsIn", math.max(0, math.ceil(left)))
					if left <= 0 then
						task.spawn(tryStart, state, true)
					end
				else
					state.model:SetAttribute("BotsIn", 0)
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		local match = matchOfPlayer[player]
		if match then
			match:playerLeft(player)
			matchOfPlayer[player] = nil
		end
	end)
end

-- Repinta as cadeiras quando alguém troca a cadeira equipada.
function Tables.refreshChair(player)
	for _, state in pairs(states) do
		for seat, p in pairs(state.occupants) do
			if p == player then
				paintSeat(seat, player)
			end
		end
	end
end

return Tables
