-- Main (Script en ServerScriptService.FindTheAnimes)
-- Genera el mapa y los personajes, detecta cuándo un jugador encuentra uno,
-- guarda el progreso en DataStore y avisa a los clientes.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DataStoreService = game:GetService("DataStoreService")
local BadgeService = game:GetService("BadgeService")

local shared = ReplicatedStorage:WaitForChild("FindTheAnimes")
local AnimeData = require(shared:WaitForChild("AnimeData"))
local MapBuilder = require(script.Parent:WaitForChild("MapBuilder"))
local CharacterBuilder = require(script.Parent:WaitForChild("CharacterBuilder"))

local TOTAL = #AnimeData.Characters
local SPAWN_POINT = Vector3.new(0, 0, 40)
local AUTOSAVE_SECONDS = 60

---------------------------------------------------------------------------
-- Remotes
---------------------------------------------------------------------------
local remotes = Instance.new("Folder")
remotes.Name = "Remotes"

local foundEvent = Instance.new("RemoteEvent")
foundEvent.Name = "Found" -- (id, count, total) al jugador que lo encontró
foundEvent.Parent = remotes

local announceEvent = Instance.new("RemoteEvent")
announceEvent.Name = "Announce" -- (texto, color) a todos
announceEvent.Parent = remotes

local getFound = Instance.new("RemoteFunction")
getFound.Name = "GetFound" -- devuelve la lista de ids encontrados
getFound.Parent = remotes

remotes.Parent = shared

---------------------------------------------------------------------------
-- Mapa y personajes
---------------------------------------------------------------------------
if not workspace:FindFirstChild("Map") then
	MapBuilder.Build()
end

-- Opcional: carpeta Workspace.AnimeSpawns con Parts llamadas como el id
-- para colocar a los personajes a mano desde Studio.
local customSpawns = workspace:FindFirstChild("AnimeSpawns")

local charactersFolder = Instance.new("Folder")
charactersFolder.Name = "AnimeCharacters"
charactersFolder.Parent = workspace

local hitboxes = {}
local tryFind -- definida más abajo

for _, def in ipairs(AnimeData.Characters) do
	local position = def.position
	local marker = customSpawns and customSpawns:FindFirstChild(def.id)
	if marker and marker:IsA("BasePart") then
		position = marker.Position - Vector3.new(0, marker.Size.Y / 2, 0)
		marker.Transparency = 1
		marker.CanCollide = false
	end

	local root
	if def.facing then
		root = CFrame.new(position) * CFrame.Angles(0, math.rad(def.facing), 0)
	else
		local target = Vector3.new(SPAWN_POINT.X, position.Y, SPAWN_POINT.Z)
		if (target - position).Magnitude < 0.1 then
			target = position + Vector3.new(0, 0, 1)
		end
		root = CFrame.lookAt(position, target)
	end

	local rarity = AnimeData.Rarities[def.rarity] or AnimeData.Rarities.Comun
	local _, hitbox, prompt = CharacterBuilder.Build(def, root, rarity.color, charactersFolder)
	hitboxes[def.id] = hitbox

	prompt.Triggered:Connect(function(player)
		tryFind(player, def.id)
	end)
	hitbox.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if player then
			tryFind(player, def.id)
		end
	end)
end

---------------------------------------------------------------------------
-- Datos de jugadores
---------------------------------------------------------------------------
local store
do
	local ok, result = pcall(function()
		return DataStoreService:GetDataStore("FindTheAnimes_v1")
	end)
	if ok then
		store = result
	else
		warn("[FindTheAnimes] DataStore no disponible, el progreso no se guardará: " .. tostring(result))
	end
end

local playerData = {} -- [player] = { found = {id=true}, count, loaded, dirty }

local function keyFor(player)
	return "u_" .. player.UserId
end

local function foundList(data)
	local list = {}
	for id in pairs(data.found) do
		table.insert(list, id)
	end
	return list
end

local function loadData(player)
	local data = { found = {}, count = 0, loaded = false, dirty = false }
	playerData[player] = data

	local saved
	if store then
		for attempt = 1, 3 do
			local ok, result = pcall(function()
				return store:GetAsync(keyFor(player))
			end)
			if ok then
				saved = result
				break
			end
			warn("[FindTheAnimes] Error cargando datos (intento " .. attempt .. "): " .. tostring(result))
			task.wait(1)
		end
	end

	if player.Parent == nil then
		playerData[player] = nil
		return
	end

	if type(saved) == "table" then
		for _, id in ipairs(saved) do
			if AnimeData.GetById(id) and not data.found[id] then
				data.found[id] = true
				data.count = data.count + 1
			end
		end
	end

	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	local stat = Instance.new("IntValue")
	stat.Name = "Encontrados"
	stat.Value = data.count
	stat.Parent = leaderstats
	leaderstats.Parent = player

	data.loaded = true
end

local function saveData(player)
	local data = playerData[player]
	if not store or not data or not data.loaded or not data.dirty then
		return
	end
	local list = foundList(data)
	local ok, err = pcall(function()
		-- Une lo guardado con lo nuevo para no perder progreso nunca
		store:UpdateAsync(keyFor(player), function(old)
			local set = {}
			local merged = {}
			for _, source in ipairs({ type(old) == "table" and old or {}, list }) do
				for _, id in ipairs(source) do
					if not set[id] then
						set[id] = true
						table.insert(merged, id)
					end
				end
			end
			return merged
		end)
	end)
	if ok then
		data.dirty = false
	else
		warn("[FindTheAnimes] Error guardando datos de " .. player.Name .. ": " .. tostring(err))
	end
end

local function awardBadge(player, badgeId)
	if not badgeId or badgeId == 0 then
		return
	end
	task.spawn(function()
		pcall(function()
			if not BadgeService:UserHasBadgeAsync(player.UserId, badgeId) then
				BadgeService:AwardBadge(player.UserId, badgeId)
			end
		end)
	end)
end

---------------------------------------------------------------------------
-- Encontrar personajes
---------------------------------------------------------------------------
tryFind = function(player, id)
	local data = playerData[player]
	if not data or not data.loaded or data.found[id] then
		return
	end

	-- Comprobación anti-trampas: el jugador tiene que estar cerca
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local hitbox = hitboxes[id]
	if not root or not hitbox then
		return
	end
	local maxDistance = hitbox.Size.Magnitude / 2 + 16
	if (root.Position - hitbox.Position).Magnitude > maxDistance then
		return
	end

	local def = AnimeData.GetById(id)
	data.found[id] = true
	data.count = data.count + 1
	data.dirty = true

	local leaderstats = player:FindFirstChild("leaderstats")
	local stat = leaderstats and leaderstats:FindFirstChild("Encontrados")
	if stat then
		stat.Value = data.count
	end

	foundEvent:FireClient(player, id, data.count, TOTAL)
	awardBadge(player, def.badgeId)

	local rarity = AnimeData.Rarities[def.rarity]
	if rarity and rarity.order >= 4 then
		announceEvent:FireAllClients(
			player.DisplayName .. " encontró a " .. def.name .. " (" .. rarity.name .. ")",
			rarity.color
		)
	end

	if data.count >= TOTAL then
		announceEvent:FireAllClients(
			"🎉 ¡" .. player.DisplayName .. " encontró a TODOS los animes! 🎉",
			Color3.fromRGB(255, 220, 80)
		)
		awardBadge(player, AnimeData.CompletionBadgeId)
		task.spawn(saveData, player)
	end
end

getFound.OnServerInvoke = function(player)
	local waited = 0
	while (not playerData[player] or not playerData[player].loaded) and waited < 15 do
		waited = waited + task.wait(0.2)
	end
	local data = playerData[player]
	if not data then
		return {}
	end
	return foundList(data)
end

---------------------------------------------------------------------------
-- Conexión / desconexión / autoguardado
---------------------------------------------------------------------------
Players.PlayerAdded:Connect(loadData)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(loadData, player)
end

Players.PlayerRemoving:Connect(function(player)
	saveData(player)
	playerData[player] = nil
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_SECONDS)
		for _, player in ipairs(Players:GetPlayers()) do
			task.spawn(saveData, player)
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for _, player in ipairs(Players:GetPlayers()) do
		pending = pending + 1
		task.spawn(function()
			saveData(player)
			pending = pending - 1
		end)
	end
	local waited = 0
	while pending > 0 and waited < 25 do
		waited = waited + task.wait(0.5)
	end
end)
