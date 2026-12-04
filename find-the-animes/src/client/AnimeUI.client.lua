-- AnimeUI (LocalScript en StarterPlayerScripts.FindTheAnimes)
-- Contador, Índice de personajes con pistas, aviso al encontrar uno,
-- marcas sobre los ya encontrados y mensajes globales.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local SoundService = game:GetService("SoundService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local shared = ReplicatedStorage:WaitForChild("FindTheAnimes")
local AnimeData = require(shared:WaitForChild("AnimeData"))
local remotes = shared:WaitForChild("Remotes")
local foundEvent = remotes:WaitForChild("Found")
local announceEvent = remotes:WaitForChild("Announce")
local getFound = remotes:WaitForChild("GetFound")

local TOTAL = #AnimeData.Characters
local found = {}
local foundCount = 0

local C = Color3.fromRGB
local BG = C(30, 26, 45)
local PANEL = C(45, 38, 68)
local PINK = C(255, 110, 190)
local FONT = Enum.Font.FredokaOne

---------------------------------------------------------------------------
-- Utilidades de interfaz
---------------------------------------------------------------------------
local function new(className, props, parent)
	local obj = Instance.new(className)
	for k, v in pairs(props) do
		obj[k] = v
	end
	obj.Parent = parent
	return obj
end

local function round(parent, radius)
	new("UICorner", { CornerRadius = UDim.new(0, radius or 12) }, parent)
end

local function stroke(parent, color, thickness)
	return new("UIStroke", {
		Color = color,
		Thickness = thickness or 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function label(parent, props)
	local base = {
		BackgroundTransparency = 1,
		Font = FONT,
		TextColor3 = C(255, 255, 255),
		TextScaled = true,
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return new("TextLabel", base, parent)
end

local function playSound(id, volume)
	local s = new("Sound", { SoundId = id, Volume = volume or 0.6 }, SoundService)
	SoundService:PlayLocalSound(s)
	task.delay(4, function()
		s:Destroy()
	end)
end

local gui = new("ScreenGui", {
	Name = "FindTheAnimesUI",
	ResetOnSpawn = false,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, playerGui)

---------------------------------------------------------------------------
-- Contador superior
---------------------------------------------------------------------------
local counter = new("Frame", {
	Size = UDim2.new(0, 280, 0, 56),
	Position = UDim2.new(0.5, -140, 0, 8),
	BackgroundColor3 = BG,
	BackgroundTransparency = 0.15,
}, gui)
round(counter, 14)
stroke(counter, PINK, 2)

local counterText = label(counter, {
	Size = UDim2.new(1, -20, 0, 30),
	Position = UDim2.new(0, 10, 0, 4),
	Text = "Encontrados: 0 / " .. TOTAL,
})

local barBack = new("Frame", {
	Size = UDim2.new(1, -20, 0, 10),
	Position = UDim2.new(0, 10, 0, 38),
	BackgroundColor3 = C(70, 60, 95),
}, counter)
round(barBack, 5)
local barFill = new("Frame", {
	Size = UDim2.new(0, 0, 1, 0),
	BackgroundColor3 = PINK,
}, barBack)
round(barFill, 5)

---------------------------------------------------------------------------
-- Índice
---------------------------------------------------------------------------
local indexButton = new("TextButton", {
	Size = UDim2.new(0, 130, 0, 48),
	Position = UDim2.new(0, 12, 0.5, -24),
	BackgroundColor3 = PINK,
	Font = FONT,
	Text = "📖 Índice",
	TextColor3 = C(255, 255, 255),
	TextScaled = true,
}, gui)
round(indexButton, 12)
new("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }, indexButton)

local panel = new("Frame", {
	Size = UDim2.new(0.85, 0, 0.78, 0),
	Position = UDim2.new(0.5, 0, 0.5, 0),
	AnchorPoint = Vector2.new(0.5, 0.5),
	BackgroundColor3 = BG,
	Visible = false,
}, gui)
round(panel, 16)
stroke(panel, PINK, 3)
new("UISizeConstraint", { MaxSize = Vector2.new(820, 580) }, panel)

label(panel, {
	Size = UDim2.new(1, -120, 0, 40),
	Position = UDim2.new(0, 16, 0, 10),
	Text = "Índice de Animes",
	TextXAlignment = Enum.TextXAlignment.Left,
})

local closeButton = new("TextButton", {
	Size = UDim2.new(0, 40, 0, 40),
	Position = UDim2.new(1, -52, 0, 10),
	BackgroundColor3 = C(220, 60, 90),
	Font = FONT,
	Text = "X",
	TextColor3 = C(255, 255, 255),
	TextScaled = true,
}, panel)
round(closeButton, 10)

local scroll = new("ScrollingFrame", {
	Size = UDim2.new(1, -24, 1, -66),
	Position = UDim2.new(0, 12, 0, 58),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 8,
	CanvasSize = UDim2.new(0, 0, 0, 0),
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
}, panel)
new("UIGridLayout", {
	CellSize = UDim2.new(0, 180, 0, 150),
	CellPadding = UDim2.new(0, 10, 0, 10),
	SortOrder = Enum.SortOrder.LayoutOrder,
	HorizontalAlignment = Enum.HorizontalAlignment.Center,
}, scroll)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8) }, scroll)

local cards = {}

local sorted = {}
for _, def in ipairs(AnimeData.Characters) do
	table.insert(sorted, def)
end
table.sort(sorted, function(a, b)
	local ra = AnimeData.Rarities[a.rarity].order
	local rb = AnimeData.Rarities[b.rarity].order
	if ra ~= rb then
		return ra < rb
	end
	return a.name < b.name
end)

for i, def in ipairs(sorted) do
	local rarity = AnimeData.Rarities[def.rarity]
	local card = new("Frame", {
		Name = def.id,
		LayoutOrder = i,
		BackgroundColor3 = PANEL,
	}, scroll)
	round(card, 12)
	stroke(card, rarity.color, 2)

	local nameLabel = label(card, {
		Size = UDim2.new(1, -12, 0, 30),
		Position = UDim2.new(0, 6, 0, 6),
		Text = "???",
	})
	local titleLabel = label(card, {
		Size = UDim2.new(1, -12, 0, 18),
		Position = UDim2.new(0, 6, 0, 36),
		Text = "",
		Font = Enum.Font.GothamMedium,
		TextColor3 = C(220, 210, 240),
	})
	label(card, {
		Size = UDim2.new(1, -12, 0, 18),
		Position = UDim2.new(0, 6, 0, 56),
		Text = rarity.name .. " · " .. def.zone,
		Font = Enum.Font.GothamBold,
		TextColor3 = rarity.color,
	})
	local hintLabel = label(card, {
		Size = UDim2.new(1, -12, 0, 62),
		Position = UDim2.new(0, 6, 0, 80),
		Text = "Pista: " .. def.hint,
		Font = Enum.Font.Gotham,
		TextColor3 = C(200, 190, 220),
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
	})
	new("UITextSizeConstraint", { MaxTextSize = 14 }, hintLabel)

	cards[def.id] = { card = card, name = nameLabel, title = titleLabel, hint = hintLabel }
end

local function refreshCard(id)
	local c = cards[id]
	local def = AnimeData.GetById(id)
	if not c or not def then
		return
	end
	if found[id] then
		c.name.Text = "✔ " .. def.name
		c.name.TextColor3 = C(140, 255, 160)
		c.title.Text = def.title
		c.hint.Text = "¡Encontrado!"
		c.card.BackgroundColor3 = C(55, 70, 80)
	else
		c.name.Text = "???"
		c.name.TextColor3 = C(255, 255, 255)
		c.title.Text = "No encontrado"
		c.hint.Text = "Pista: " .. def.hint
		c.card.BackgroundColor3 = PANEL
	end
end

local function refreshCounter()
	counterText.Text = "Encontrados: " .. foundCount .. " / " .. TOTAL
	TweenService:Create(barFill, TweenInfo.new(0.4), {
		Size = UDim2.new(math.clamp(foundCount / TOTAL, 0, 1), 0, 1, 0),
	}):Play()
end

indexButton.MouseButton1Click:Connect(function()
	panel.Visible = not panel.Visible
end)
closeButton.MouseButton1Click:Connect(function()
	panel.Visible = false
end)

---------------------------------------------------------------------------
-- Aviso "¡Encontraste a ...!"
---------------------------------------------------------------------------
local popup = new("Frame", {
	Size = UDim2.new(0, 380, 0, 110),
	Position = UDim2.new(0.5, -190, 0, -130),
	BackgroundColor3 = BG,
	ZIndex = 5,
}, gui)
round(popup, 16)
local popupStroke = stroke(popup, PINK, 3)
local popupTitle = label(popup, {
	Size = UDim2.new(1, -20, 0, 26),
	Position = UDim2.new(0, 10, 0, 8),
	Text = "¡ENCONTRASTE A!",
	TextColor3 = C(255, 230, 120),
	ZIndex = 5,
})
local popupName = label(popup, {
	Size = UDim2.new(1, -20, 0, 40),
	Position = UDim2.new(0, 10, 0, 34),
	Text = "",
	ZIndex = 5,
})
local popupRarity = label(popup, {
	Size = UDim2.new(1, -20, 0, 24),
	Position = UDim2.new(0, 10, 0, 78),
	Text = "",
	Font = Enum.Font.GothamBold,
	ZIndex = 5,
})

local popupToken = 0
local function showFound(def)
	local rarity = AnimeData.Rarities[def.rarity]
	popupName.Text = def.name .. " — " .. def.title
	popupRarity.Text = rarity.name
	popupRarity.TextColor3 = rarity.color
	popupStroke.Color = rarity.color

	popupToken = popupToken + 1
	local token = popupToken
	popup.Position = UDim2.new(0.5, -190, 0, -130)
	TweenService:Create(popup, TweenInfo.new(0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, -190, 0, 76),
	}):Play()
	task.delay(3, function()
		if token == popupToken then
			TweenService:Create(popup, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, -190, 0, -130),
			}):Play()
		end
	end)
end

---------------------------------------------------------------------------
-- Mensajes globales (abajo a la derecha)
---------------------------------------------------------------------------
local feed = new("Frame", {
	Size = UDim2.new(0, 360, 0, 200),
	Position = UDim2.new(1, -372, 1, -212),
	BackgroundTransparency = 1,
}, gui)
new("UIListLayout", {
	VerticalAlignment = Enum.VerticalAlignment.Bottom,
	SortOrder = Enum.SortOrder.LayoutOrder,
	Padding = UDim.new(0, 6),
}, feed)

local feedOrder = 0
local function addFeed(text, color)
	feedOrder = feedOrder + 1
	local item = label(feed, {
		Size = UDim2.new(1, 0, 0, 30),
		LayoutOrder = feedOrder,
		BackgroundTransparency = 0.25,
		BackgroundColor3 = BG,
		Text = text,
		TextColor3 = color or C(255, 255, 255),
	})
	round(item, 8)
	new("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }, item)
	task.delay(7, function()
		local t = TweenService:Create(item, TweenInfo.new(0.6), { TextTransparency = 1, BackgroundTransparency = 1 })
		t:Play()
		t.Completed:Wait()
		item:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Celebración al completar
---------------------------------------------------------------------------
local function celebrate()
	local banner = label(gui, {
		Size = UDim2.new(0.7, 0, 0, 90),
		Position = UDim2.new(0.15, 0, 0.4, 0),
		BackgroundTransparency = 0.1,
		BackgroundColor3 = C(255, 110, 190),
		Text = "🎉 ¡Encontraste a TODOS los animes! 🎉",
		ZIndex = 10,
	})
	round(banner, 18)
	stroke(banner, C(255, 230, 120), 4)
	playSound("rbxasset://sounds/victory.wav", 0.8)
	task.delay(6, function()
		banner:Destroy()
	end)
end

---------------------------------------------------------------------------
-- Marcas sobre los personajes ya encontrados
---------------------------------------------------------------------------
local charactersFolder = workspace:WaitForChild("AnimeCharacters")

local function applyMarker(id)
	if not found[id] then
		return
	end
	local model = charactersFolder:FindFirstChild(id)
	local def = AnimeData.GetById(id)
	if not model or not def then
		return
	end
	local hitbox = model:FindFirstChild("Hitbox") or model:WaitForChild("Hitbox", 5)
	if not hitbox then
		return
	end
	local prompt = hitbox:FindFirstChildOfClass("ProximityPrompt")
	if prompt then
		prompt.Enabled = false
	end
	if playerGui:FindFirstChild("Marker_" .. id) then
		return
	end
	local board = new("BillboardGui", {
		Name = "Marker_" .. id,
		Adornee = hitbox,
		Size = UDim2.new(0, 170, 0, 36),
		ExtentsOffsetWorldSpace = Vector3.new(0, 1, 0),
		MaxDistance = 150,
		ResetOnSpawn = false,
	}, playerGui)
	label(board, {
		Size = UDim2.new(1, 0, 1, 0),
		Text = "✔ " .. def.name,
		TextColor3 = C(140, 255, 160),
		TextStrokeTransparency = 0.3,
	})
end

charactersFolder.ChildAdded:Connect(function(child)
	applyMarker(child.Name)
end)

---------------------------------------------------------------------------
-- Eventos del servidor
---------------------------------------------------------------------------
local function markFound(id)
	if found[id] or not AnimeData.GetById(id) then
		return false
	end
	found[id] = true
	foundCount = foundCount + 1
	refreshCard(id)
	applyMarker(id)
	return true
end

foundEvent.OnClientEvent:Connect(function(id, count)
	if markFound(id) then
		foundCount = count or foundCount
		refreshCounter()
		showFound(AnimeData.GetById(id))
		playSound("rbxasset://sounds/electronicpingshort.wav", 0.7)
		if foundCount >= TOTAL then
			task.delay(1, celebrate)
		end
	end
end)

announceEvent.OnClientEvent:Connect(function(text, color)
	addFeed(text, color)
end)

for _, def in ipairs(AnimeData.Characters) do
	refreshCard(def.id)
end
refreshCounter()

task.spawn(function()
	local ok, list = pcall(function()
		return getFound:InvokeServer()
	end)
	if ok and type(list) == "table" then
		for _, id in ipairs(list) do
			markFound(id)
		end
		refreshCounter()
	end
	addFeed("¡Encuentra a los " .. TOTAL .. " animes escondidos por el mapa!", C(255, 200, 230))
end)
