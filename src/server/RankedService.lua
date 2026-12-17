-- Ranqueada: fila por nível (pontos de ranque parecidos), partidas na Arena Ranqueada,
-- pontos que sobem e descem, sequência de vitórias, divisões, recompensas e top global.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage.Shared
local Config = require(Shared.Config)
local Ranked = require(Shared.Ranked)

local PlayerData = require(script.Parent.PlayerData)
local Match = require(script.Parent.Match)
local Bots = require(script.Parent.Bots)

local RankedService = {}

local R = Config.RANKED
local QUEUE_MODES = { "ranked1", "ranked4" }
-- Só no Roblox Studio (teste sozinho): bots completam a fila depois de alguns segundos.
-- No jogo publicado a ranqueada é sempre só entre pessoas.
local STUDIO_BOT_FILL = 12

local deps
local queues = { ranked1 = {}, ranked4 = {} }
local arenaTables = { ranked1 = {}, ranked4 = {} } -- { model, seats, busy }
local matchOfPlayer = {}
local assignedSeat = {} -- [player] = seat

-- Títulos ganhos ao chegar numa divisão
local TIER_REWARDS = { gold = "title_ranked_gold", diamond = "title_ranked_diamond", legend = "title_ranked_legend" }

local function queueOf(player)
	for modeId, q in pairs(queues) do
		for i, e in ipairs(q) do
			if e.player == player then
				return modeId, i
			end
		end
	end
	return nil
end

local function removeFromQueue(player)
	local modeId, index = queueOf(player)
	if modeId then
		table.remove(queues[modeId], index)
	end
end

function RankedService.matchOf(player)
	return matchOfPlayer[player]
end

function RankedService.isBusy(player)
	return matchOfPlayer[player] ~= nil or queueOf(player) ~= nil
end

function RankedService.leaveQueue(player)
	if queueOf(player) then
		removeFromQueue(player)
		deps.send(player, "rankedQueue", { inQueue = false })
	end
end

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

local function freeTable(modeId)
	for _, t in ipairs(arenaTables[modeId]) do
		if not t.busy then
			return t
		end
	end
	return nil
end

local function sitPlayer(player, seat)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return false
	end
	assignedSeat[player] = seat
	character:PivotTo(seat.CFrame * CFrame.new(0, 3, 0))
	task.wait(0.15)
	seat:Sit(humanoid)
	return true
end

local function unseat(player)
	local seat = assignedSeat[player]
	assignedSeat[player] = nil
	if seat then
		local weld = seat:FindFirstChild("SeatWeld")
		if weld then
			weld:Destroy()
		end
	end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Sit = false
	end
	if character and deps.arenaReturn then
		character:PivotTo(CFrame.new(deps.arenaReturn + Vector3.new(math.random(-6, 6), 0, math.random(-6, 6))))
	end
end

-- Pontos de cada jogador depois da partida
local function applyResults(match, humans)
	local entries = {}
	for _, p in ipairs(match.participants) do
		table.insert(entries, { id = p.id, score = p.total, left = p.left })
	end
	local places = Ranked.placements(entries)
	local input = {}
	local dataById = {}
	for _, h in ipairs(humans) do
		local data = PlayerData.get(h.player)
		if data then
			dataById[h.id] = { data = data, player = h.player }
			table.insert(input, { id = h.id, rp = data.rp, place = places[h.id], matchesThisSeason = data.rankedMatches, streak = data.rankedStreak })
		end
	end
	-- bots (só no Studio) entram no cálculo com os mesmos pontos do jogador
	local refRp = input[1] and input[1].rp or 0
	for _, p in ipairs(match.participants) do
		if p.isBot then
			table.insert(input, { id = p.id, rp = refRp, place = places[p.id], matchesThisSeason = 99, streak = 0 })
		end
	end
	local deltas = Ranked.computeDeltas(input)
	for id, info in pairs(dataById) do
		local data, player = info.data, info.player
		local d = deltas[id]
		local before = data.rp
		data.rankedPending = 0
		data.rp = math.max(0, data.rp + d.delta)
		data.rankedMatches += 1
		if d.won then
			data.rankedWins += 1
			data.rankedStreak += 1
		else
			data.rankedStreak = 0
		end
		data.rankedBestRp = math.max(data.rankedBestRp or 0, data.rp)
		local coins = d.won and R.WIN_COINS or R.PLAY_COINS
		data.coins += coins
		local tierAfter = Ranked.tierFor(data.rp)
		local reward = TIER_REWARDS[tierAfter.id]
		local newTitle = nil
		if reward and not data.owned[reward] then
			data.owned[reward] = true
			newTitle = reward
		end
		PlayerData.updateLeaderstats(player)
		if player.Parent == Players then
			deps.send(player, "rankedResult", {
				before = before,
				after = data.rp,
				delta = data.rp - before,
				won = d.won,
				place = places[id],
				players = #match.participants,
				streak = data.rankedStreak,
				coins = coins,
				promoted = Ranked.label(data.rp) ~= Ranked.label(before) and data.rp > before,
				demoted = Ranked.label(data.rp) ~= Ranked.label(before) and data.rp < before,
				newTitle = newTitle,
			})
		end
	end
end

local function startMatch(modeId, group, arenaTable)
	arenaTable.busy = true
	local humans = {}
	local participants = {}
	local realPlayers = {}
	for i, entry in ipairs(group) do
		if entry.bot then
			table.insert(participants, { name = Bots.makeName(i), isBot = true, team = i })
		else
			removeFromQueue(entry.player)
			table.insert(realPlayers, entry)
			local seat = arenaTable.seats[i]
			sitPlayer(entry.player, seat)
			if deps.paintSeat then
				deps.paintSeat(seat, entry.player)
			end
			local data = PlayerData.get(entry.player)
			if data then
				-- se sair no meio, perde o máximo
				data.rankedPending = R.MAX_LOSS
			end
			table.insert(participants, { player = entry.player, name = entry.player.DisplayName, isBot = false, team = i, badge = deps.badgeOf(entry.player) })
			deps.send(entry.player, "rankedFound", { mode = modeId })
		end
	end
	group = realPlayers
	arenaTable.model:SetAttribute("State", "playing")
	arenaTable.model:SetAttribute("Count", #group)

	local match
	match = Match.new({
		bank = deps.bank,
		send = deps.send,
		languageOf = deps.languageOf,
		recentQuestions = deps.recentQuestions,
		onRound = function(round, total)
			arenaTable.model:SetAttribute("Round", round)
			arenaTable.model:SetAttribute("TotalRounds", total)
		end,
	}, modeId, participants, { "general" })
	for _, entry in ipairs(group) do
		matchOfPlayer[entry.player] = match
	end
	for _, p in ipairs(match.participants) do
		if not p.isBot and p.player then
			table.insert(humans, p)
		end
	end

	task.spawn(function()
		local ok, err = pcall(function()
			match:run()
		end)
		if not ok then
			warn("[NinguemDisse] erro na ranqueada: " .. tostring(err))
			for _, h in ipairs(humans) do
				local data = PlayerData.get(h.player)
				if data then
					data.rankedPending = 0 -- erro nosso: ninguém perde pontos
				end
				deps.send(h.player, "aborted", {})
			end
		else
			applyResults(match, humans)
		end
		task.wait(5)
		for _, h in ipairs(humans) do
			matchOfPlayer[h.player] = nil
			if h.player.Parent == Players and not h.left then
				unseat(h.player)
			end
		end
		if deps.paintSeat then
			for _, seat in ipairs(arenaTable.seats) do
				deps.paintSeat(seat, nil)
			end
		end
		arenaTable.busy = false
		arenaTable.model:SetAttribute("State", "waiting")
		arenaTable.model:SetAttribute("Round", 0)
		arenaTable.model:SetAttribute("Count", 0)
	end)
end

-- Procura grupos com pontos parecidos. A faixa aceita cresce com o tempo de espera.
local function matchmake(modeId)
	local queue = queues[modeId]
	local needed = Config.MODES[modeId].teams
	if #queue < needed then
		return
	end
	table.sort(queue, function(a, b)
		return a.rp < b.rp
	end)
	local now = os.clock()
	local i = 1
	while i <= #queue - needed + 1 do
		local group = {}
		local oldest = now
		for k = i, i + needed - 1 do
			table.insert(group, queue[k])
			oldest = math.min(oldest, queue[k].joinedAt)
		end
		local spread = group[#group].rp - group[1].rp
		local allowed = R.MATCH_RANGE_START + R.MATCH_RANGE_GROWTH * (now - oldest)
		local arenaTable = freeTable(modeId)
		if not arenaTable then
			return
		end
		if spread <= allowed then
			startMatch(modeId, group, arenaTable)
			-- startMatch tira os jogadores da fila; recomeça a busca
			i = 1
			if #queue < needed then
				return
			end
		else
			i += 1
		end
	end
end

local function studioBotFill(modeId)
	if not RunService:IsStudio() then
		return
	end
	local queue = queues[modeId]
	local first = queue[1]
	if not first or os.clock() - first.joinedAt < STUDIO_BOT_FILL then
		return
	end
	local arenaTable = freeTable(modeId)
	if not arenaTable then
		return
	end
	local group = { first }
	for _ = 2, Config.MODES[modeId].teams do
		table.insert(group, { bot = true, rp = first.rp })
	end
	startMatch(modeId, group, arenaTable)
end

function RankedService.init(dependencies)
	deps = dependencies
	for _, model in ipairs(deps.tablesFolder:GetChildren()) do
		local modeId = model:GetAttribute("Mode")
		if model:GetAttribute("Ranked") and arenaTables[modeId] then
			local seats = seatsOf(model)
			table.insert(arenaTables[modeId], { model = model, seats = seats, busy = false })
			for _, seat in ipairs(seats) do
				seat:GetPropertyChangedSignal("Occupant"):Connect(function()
					local humanoid = seat.Occupant
					local player = humanoid and Players:GetPlayerFromCharacter(humanoid.Parent)
					if player and assignedSeat[player] ~= seat then
						-- só quem a fila colocou aqui pode sentar
						humanoid.Sit = false
						humanoid.Jump = true
					end
				end)
			end
		end
	end

	local remotes = deps.remotes
	remotes.JoinRanked.OnServerEvent:Connect(function(player, modeId)
		if not table.find(QUEUE_MODES, modeId) or matchOfPlayer[player] or deps.isBusyElsewhere(player) then
			return
		end
		local data = PlayerData.get(player)
		if not data then
			return
		end
		removeFromQueue(player)
		table.insert(queues[modeId], { player = player, rp = data.rp, joinedAt = os.clock() })
	end)
	remotes.LeaveRanked.OnServerEvent:Connect(function(player)
		removeFromQueue(player)
		deps.send(player, "rankedQueue", { inQueue = false })
	end)
	remotes.GetRankedInfo.OnServerInvoke = function(player)
		local data = PlayerData.get(player)
		local top = {}
		for i, entry in ipairs(deps.topRp()) do
			table.insert(top, { rank = i, name = entry.name, rp = entry.value, isYou = entry.userId == player.UserId })
		end
		return {
			season = R.SEASON,
			rp = data and data.rp or 0,
			wins = data and data.rankedWins or 0,
			matches = data and data.rankedMatches or 0,
			streak = data and data.rankedStreak or 0,
			best = data and data.rankedBestRp or 0,
			placementLeft = data and math.max(0, R.PLACEMENT_MATCHES - data.rankedMatches) or R.PLACEMENT_MATCHES,
			top = top,
			queueSizes = { ranked1 = #queues.ranked1, ranked4 = #queues.ranked4 },
		}
	end

	-- quem levanta da cadeira no meio da ranqueada desiste (perde pontos)
	local function watch(player)
		player.CharacterAdded:Connect(function(character)
			local humanoid = character:WaitForChild("Humanoid", 10)
			if humanoid then
				humanoid.Seated:Connect(function(active)
					if not active and matchOfPlayer[player] and assignedSeat[player] then
						local match = matchOfPlayer[player]
						match:playerLeft(player)
						for _, p in ipairs(match.participants) do
							if p.player == player then
								p.left = true
							end
						end
						assignedSeat[player] = nil
						deps.send(player, "leftTable", {})
					end
				end)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerRemoving:Connect(function(player)
		removeFromQueue(player)
		local match = matchOfPlayer[player]
		if match then
			match:playerLeft(player)
		end
		matchOfPlayer[player] = nil
		assignedSeat[player] = nil
	end)

	task.spawn(function()
		while true do
			task.wait(1)
			for _, modeId in ipairs(QUEUE_MODES) do
				local ok, err = pcall(function()
					matchmake(modeId)
					studioBotFill(modeId)
				end)
				if not ok then
					warn("[NinguemDisse] matchmaking: " .. tostring(err))
				end
				local now = os.clock()
				for _, e in ipairs(queues[modeId]) do
					deps.send(e.player, "rankedQueue", {
						inQueue = true,
						mode = modeId,
						waited = math.floor(now - e.joinedAt),
						size = #queues[modeId],
						needed = Config.MODES[modeId].teams,
					})
				end
			end
		end
	end)
end

return RankedService
