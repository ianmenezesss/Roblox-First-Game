-- Raridade dinâmica: conta quantas vezes cada resposta foi dada no mundo todo.
-- Com amostra suficiente (Config.DYNAMIC_RARITY.MIN_SAMPLES), a raridade real substitui a do banco.
-- Grava em lote a cada minuto para não estourar o limite do DataStore.

local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scoring = require(ReplicatedStorage.Shared.Scoring)

local RarityStats = {}

local store = DataStoreService:GetDataStore("MenteRara_AnswerStats_v1")
local pending = {} -- [questionId] = { [answerId] = n }
local cache = {} -- [questionId] = { stats = {}, total = n, fetchedAt = t }
local CACHE_SECONDS = 600

function RarityStats.record(questionId, answerIds)
	local bucket = pending[questionId]
	if not bucket then
		bucket = {}
		pending[questionId] = bucket
	end
	for _, id in ipairs(answerIds) do
		bucket[id] = (bucket[id] or 0) + 1
	end
end

local function flush()
	local batch = pending
	pending = {}
	for questionId, counts in pairs(batch) do
		pcall(function()
			store:UpdateAsync(questionId, function(old)
				old = old or { total = 0, stats = {} }
				for id, n in pairs(counts) do
					old.stats[id] = (old.stats[id] or 0) + n
					old.total += n
				end
				return old
			end)
		end)
		task.wait(0.2)
	end
end

-- Retorna o mapa answerId -> tier (ou nil se ainda não houver dados suficientes).
function RarityStats.tierOverride(questionId)
	local entry = cache[questionId]
	if not entry or os.clock() - entry.fetchedAt > CACHE_SECONDS then
		local ok, data = pcall(function()
			return store:GetAsync(questionId)
		end)
		entry = { fetchedAt = os.clock(), stats = {}, total = 0 }
		if ok and type(data) == "table" then
			entry.stats = data.stats or {}
			entry.total = data.total or 0
		end
		cache[questionId] = entry
	end
	return Scoring.dynamicTiers(entry.stats, entry.total)
end

function RarityStats.init()
	task.spawn(function()
		while true do
			task.wait(60)
			flush()
		end
	end)
	game:BindToClose(flush)
end

return RarityStats
