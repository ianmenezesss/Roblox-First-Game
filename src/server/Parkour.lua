-- Torre do Cérebro: checkpoints, lava, volta ao checkpoint e prêmio no topo (1 vez por dia).

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local PlayerData = require(script.Parent.PlayerData)

local Parkour = {}

local REWARD_COINS = 150
local REWARD_TITLE = "title_climber"

local checkpoints = {} -- [number] = part
local diedInParkour = {} -- [player] = true

local function characterOf(part)
	local model = part:FindFirstAncestorOfClass("Model")
	local humanoid = model and model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		return Players:GetPlayerFromCharacter(model), humanoid
	end
	return nil
end

function Parkour.teleportToCheckpoint(player)
	local data = PlayerData.get(player)
	local index = data and data.parkourCheckpoint or 0
	local target = checkpoints[index]
	local character = player.Character
	if target and character then
		character:PivotTo(target.CFrame * CFrame.new(0, 4, 0))
		return true
	end
	return false
end

-- Prêmio do topo: só quem chegou ao último checkpoint
function Parkour.claimReward(player)
	local data = PlayerData.get(player)
	if not data then
		return false, "nodata"
	end
	local maxIndex = 0
	for index in pairs(checkpoints) do
		maxIndex = math.max(maxIndex, index)
	end
	if (data.parkourCheckpoint or 0) < maxIndex then
		return false, "notTop"
	end
	local today = os.date("!%Y-%m-%d")
	if data.parkourRewardDay == today then
		return false, "done"
	end
	data.parkourRewardDay = today
	data.coins += REWARD_COINS
	data.owned[REWARD_TITLE] = true
	PlayerData.updateLeaderstats(player)
	return true, REWARD_COINS
end

function Parkour.init(folder, onCheckpoint)
	for _, part in ipairs(folder:GetDescendants()) do
		if part:IsA("BasePart") then
			local cp = part:GetAttribute("Checkpoint")
			if cp then
				checkpoints[cp] = part
				part.Touched:Connect(function(hit)
					local player = characterOf(hit)
					local data = player and PlayerData.get(player)
					if data and (data.parkourCheckpoint or 0) < cp then
						data.parkourCheckpoint = cp
						if onCheckpoint then
							onCheckpoint(player, cp)
						end
					end
				end)
			end
		end
	end

	-- tudo que tem o atributo Kill (lava do parkour e o oceano lá embaixo)
	for _, part in ipairs(Workspace:GetDescendants()) do
		if part:IsA("BasePart") and part:GetAttribute("Kill") then
			part.Touched:Connect(function(hit)
				local player, humanoid = characterOf(hit)
				if humanoid and humanoid.Health > 0 then
					if player and part:IsDescendantOf(folder) then
						diedInParkour[player] = true
					end
					humanoid.Health = 0
				end
			end)
		end
	end

	-- quem morreu na torre volta no último checkpoint
	local function watch(player)
		player.CharacterAdded:Connect(function(character)
			if diedInParkour[player] then
				diedInParkour[player] = nil
				character:WaitForChild("HumanoidRootPart", 5)
				task.wait(0.3)
				Parkour.teleportToCheckpoint(player)
			end
		end)
	end
	Players.PlayerAdded:Connect(watch)
	for _, p in ipairs(Players:GetPlayers()) do
		watch(p)
	end
	Players.PlayerRemoving:Connect(function(p)
		diedInParkour[p] = nil
	end)
end

return Parkour
