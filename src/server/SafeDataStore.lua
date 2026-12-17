-- Abre DataStores sem travar o jogo quando eles não estão disponíveis
-- (lugar ainda não publicado, ou Studio sem "Enable Studio Access to API Services").
-- Nesses casos, os dados ficam só na memória do servidor e somem ao fechar.

local DataStoreService = game:GetService("DataStoreService")

local SafeDataStore = {}

local warned = false

local function memoryStore()
	local data = {}
	local store = {}
	function store:GetAsync(key)
		return data[key]
	end
	function store:SetAsync(key, value)
		data[key] = value
	end
	function store:UpdateAsync(key, fn)
		data[key] = fn(data[key])
		return data[key]
	end
	function store:GetSortedAsync(ascending, pageSize)
		local list = {}
		for k, v in pairs(data) do
			table.insert(list, { key = k, value = v })
		end
		table.sort(list, function(a, b)
			if ascending then
				return a.value < b.value
			end
			return a.value > b.value
		end)
		local page = {}
		for i = 1, math.min(pageSize or 10, #list) do
			page[i] = list[i]
		end
		return {
			GetCurrentPage = function()
				return page
			end,
		}
	end
	return store
end

local function open(method, name)
	local ok, store = pcall(function()
		return DataStoreService[method](DataStoreService, name)
	end)
	if ok and store then
		-- confirma que dá para ler de verdade
		local readable = pcall(function()
			store:GetAsync("__ping")
		end)
		if readable then
			return store
		end
	end
	if not warned then
		warned = true
		warn("[NinguemDisse] DataStore indisponível: salvando só na memória. Publique o jogo e ative 'Enable Studio Access to API Services' para salvar de verdade.")
	end
	return memoryStore()
end

function SafeDataStore.get(name)
	return open("GetDataStore", name)
end

function SafeDataStore.getOrdered(name)
	return open("GetOrderedDataStore", name)
end

return SafeDataStore
