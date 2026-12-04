-- MapBuilder (ModuleScript en ServerScriptService.FindTheAnimes)
-- Genera el mapa con piezas: Pueblo (spawn), Bosque, Cripta, Templo,
-- Montaña, Playa con isla y un camino de plataformas hacia las nubes.
-- Si ya existe una carpeta "Map" en Workspace (tu propio mapa), no se genera.

local Lighting = game:GetService("Lighting")

local MapBuilder = {}

local C = Color3.fromRGB
local V = Vector3.new
local rad = math.rad
local M = Enum.Material

local function part(parent, name, size, cframe, color, material, extra)
	local p = Instance.new("Part")
	p.Name = name
	p.Anchored = true
	if extra and extra.Shape then
		p.Shape = extra.Shape
	end
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = material or M.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if extra then
		for k, v in pairs(extra) do
			if k ~= "Shape" then
				p[k] = v
			end
		end
	end
	p.Parent = parent
	return p
end

local function at(x, y, z)
	return CFrame.new(x, y, z)
end

local function folder(parent, name)
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function truss(parent, height, cframe)
	local t = Instance.new("TrussPart")
	t.Name = "Escalera"
	t.Anchored = true
	t.Size = V(2, height, 2)
	t.CFrame = cframe
	t.Color = C(120, 85, 50)
	t.Material = M.Wood
	t.Parent = parent
	return t
end

local function sign(parent, text, x, z, yaw)
	local base = at(x, 0, z) * CFrame.Angles(0, rad(yaw), 0)
	part(parent, "SignPost", V(0.6, 6, 0.6), base * at(0, 3, 0), C(110, 80, 50), M.Wood)
	local board = part(parent, "Sign", V(12, 3, 0.4), base * at(0, 6.5, 0), C(250, 240, 220), M.Wood)
	for _, face in ipairs({ Enum.NormalId.Front, Enum.NormalId.Back }) do
		local g = Instance.new("SurfaceGui")
		g.Face = face
		g.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		g.PixelsPerStud = 40
		g.Parent = board
		local t = Instance.new("TextLabel")
		t.Size = UDim2.new(1, 0, 1, 0)
		t.BackgroundTransparency = 1
		t.Text = text
		t.TextScaled = true
		t.Font = Enum.Font.FredokaOne
		t.TextColor3 = C(60, 40, 30)
		t.Parent = g
	end
end

-- Casa hueca con puerta en su cara -Z local. yaw gira la casa.
local function house(parent, name, cx, cz, yaw, w, d, h, wallColor, roofColor, withLadder)
	local base = at(cx, 0, cz) * CFrame.Angles(0, rad(yaw), 0)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	local function L(x, y, z)
		return base * at(x, y, z)
	end
	local doorW, doorH = 6, 9
	local segW = (w - doorW) / 2
	part(m, "Back", V(w, h, 1), L(0, h / 2, d / 2 - 0.5), wallColor, M.Brick)
	part(m, "Left", V(1, h, d), L(-w / 2 + 0.5, h / 2, 0), wallColor, M.Brick)
	part(m, "Right", V(1, h, d), L(w / 2 - 0.5, h / 2, 0), wallColor, M.Brick)
	part(m, "FrontL", V(segW, h, 1), L(-(doorW / 2 + segW / 2), h / 2, -d / 2 + 0.5), wallColor, M.Brick)
	part(m, "FrontR", V(segW, h, 1), L(doorW / 2 + segW / 2, h / 2, -d / 2 + 0.5), wallColor, M.Brick)
	part(m, "Lintel", V(doorW, h - doorH, 1), L(0, doorH + (h - doorH) / 2, -d / 2 + 0.5), wallColor, M.Brick)
	part(m, "Floor", V(w - 2, 0.2, d - 2), L(0, 0.1, 0), C(160, 115, 70), M.WoodPlanks)
	part(m, "Roof", V(w + 2, 1, d + 2), L(0, h + 0.5, 0), roofColor, M.Slate)
	part(m, "RoofTop", V(w * 0.6, 2, d + 2), L(0, h + 2, 0), roofColor, M.Slate)
	part(m, "WindowL", V(0.2, 3, 4), L(-w / 2 - 0.05, h * 0.6, 0), C(170, 220, 255), M.Glass, { Transparency = 0.3 })
	part(m, "WindowR", V(0.2, 3, 4), L(w / 2 + 0.05, h * 0.6, 0), C(170, 220, 255), M.Glass, { Transparency = 0.3 })
	local lamp = part(m, "Lamp", V(1, 1, 1), L(0, h - 1.5, 0), C(255, 230, 170), M.Neon, { CanCollide = false })
	local light = Instance.new("PointLight")
	light.Range = 14
	light.Brightness = 0.8
	light.Color = C(255, 220, 160)
	light.Parent = lamp
	if withLadder then
		truss(m, h + 1, L(w / 2 + 2, (h + 1) / 2, 0))
	end
	return m
end

local function tree(parent, x, z, h, rng)
	local leafColors = { C(60, 150, 70), C(70, 170, 80), C(45, 125, 60), C(90, 160, 60) }
	part(parent, "Trunk", V(2.5, h, 2.5), at(x, h / 2, z), C(110, 75, 45), M.Wood)
	local size = h * 0.85
	part(parent, "Leaves", V(size, size, size), at(x, h + size * 0.25, z),
		leafColors[rng:NextInteger(1, #leafColors)], M.Grass, { Shape = Enum.PartType.Ball })
end

local function palm(parent, x, z)
	local top = at(x, 0, z) * CFrame.Angles(0, 0, rad(10)) * at(0, 14, 0)
	part(parent, "PalmTrunk", V(1.5, 14, 1.5), at(x, 0, z) * CFrame.Angles(0, 0, rad(10)) * at(0, 7, 0), C(150, 110, 70), M.Wood)
	for i = 0, 4 do
		local cf = top * CFrame.Angles(0, rad(i * 72), 0) * CFrame.Angles(rad(-20), 0, 0) * at(0, 0, -4)
		part(parent, "PalmLeaf", V(2.5, 0.4, 8), cf, C(70, 170, 70), M.Grass, { CanCollide = false })
	end
end

local function buildTown(map)
	local town = folder(map, "Pueblo")
	part(town, "Plaza", V(70, 0.2, 70), at(0, 0.1, 0), C(200, 190, 170), M.Cobblestone)
	-- Fuente
	part(town, "FountainBase", V(2, 20, 20), at(0, 1, 0) * CFrame.Angles(0, 0, rad(90)), C(220, 220, 225), M.Marble, { Shape = Enum.PartType.Cylinder })
	part(town, "FountainWater", V(0.4, 17, 17), at(0, 2.1, 0) * CFrame.Angles(0, 0, rad(90)), C(90, 170, 255), M.Glass, { Shape = Enum.PartType.Cylinder, Transparency = 0.3, CanCollide = false })
	part(town, "FountainPillar", V(2, 6, 2), at(0, 5, 0), C(220, 220, 225), M.Marble)
	part(town, "FountainTop", V(4, 4, 4), at(0, 9, 0), C(120, 200, 255), M.Neon, { Shape = Enum.PartType.Ball, CanCollide = false })

	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "SpawnLocation"
	spawn.Anchored = true
	spawn.Size = V(12, 1, 12)
	spawn.CFrame = at(0, 0.5, 40)
	spawn.Color = C(255, 140, 200)
	spawn.Material = M.Neon
	spawn.Duration = 0
	spawn.Parent = town

	house(town, "CasaNO", -40, 20, -90, 18, 18, 12, C(240, 220, 190), C(200, 70, 60), false)
	house(town, "CasaNE", 40, 20, 90, 18, 18, 12, C(220, 235, 250), C(60, 110, 200), false)
	house(town, "CasaSO", -40, -30, -90, 18, 18, 12, C(250, 230, 210), C(90, 160, 90), false)
	house(town, "CasaSE", 40, -30, 90, 18, 18, 12, C(255, 240, 200), C(230, 140, 40), true)

	-- Caminos
	part(town, "RoadTemple", V(12, 0.2, 145), at(0, 0.1, -107), C(150, 140, 130), M.Pavement)
	part(town, "RoadBeach", V(12, 0.2, 110), at(0, 0.1, 95), C(150, 140, 130), M.Pavement)
	part(town, "RoadForest", V(70, 0.2, 10), at(-70, 0.1, 5), C(150, 140, 130), M.Pavement)
	part(town, "RoadMountain", V(105, 0.2, 10), at(87, 0.1, 5), C(150, 140, 130), M.Pavement)

	sign(town, "¡FIND THE ANIMES!", 0, 52, 0)
	sign(town, "⬅ Bosque", -45, 5, 90)
	sign(town, "Montaña ➡", 45, 5, -90)
end

local function buildForest(map)
	local forest = folder(map, "Bosque")
	local rng = Random.new(2024)
	local keepClear = {
		{ x = -140, z = 40, r = 13 }, -- Pocho y sus arbustos
		{ x = -235, z = -60, r = 9 }, -- Rin
		{ x = -190, z = 140, r = 16 }, -- Cripta
		{ x = -70, z = 5, r = 8 },
	}
	local placed = 0
	local tries = 0
	while placed < 55 and tries < 600 do
		tries = tries + 1
		local x = rng:NextNumber(-260, -100)
		local z = rng:NextNumber(-90, 175)
		local ok = math.abs(z - 5) > 7 or x < -110
		for _, c in ipairs(keepClear) do
			local dx, dz = x - c.x, z - c.z
			if dx * dx + dz * dz < c.r * c.r then
				ok = false
			end
		end
		if ok then
			tree(forest, x, z, rng:NextNumber(12, 22), rng)
			placed = placed + 1
		end
	end

	-- Anillo de arbustos que esconde a Pocho
	for i = 0, 7 do
		if i ~= 2 then
			local a = rad(i * 45)
			part(forest, "Bush", V(5, 5, 5), at(-140 + math.cos(a) * 5, 1.8, 40 + math.sin(a) * 5),
				C(70, 150, 60), M.Grass, { Shape = Enum.PartType.Ball })
		end
	end

	-- Cripta oscura
	local crypt = house(forest, "Cripta", -190, 140, -90, 16, 16, 10, C(60, 55, 70), C(35, 30, 45), false)
	local lamp = crypt:FindFirstChild("Lamp")
	if lamp then
		lamp:Destroy()
	end
	for _, z in ipairs({ 132, 148 }) do
		local torch = part(forest, "Torch", V(0.6, 0.6, 0.6), at(-181, 6, z), C(170, 60, 255), M.Neon, { CanCollide = false })
		local l = Instance.new("PointLight")
		l.Color = C(170, 60, 255)
		l.Range = 10
		l.Parent = torch
	end
	sign(forest, "Cripta... ¿te atreves?", -170, 128, -90)
end

local function buildTemple(map)
	local temple = folder(map, "Templo")
	local red = C(200, 40, 40)
	-- Torii
	part(temple, "ToriiL", V(2, 18, 2), at(-12, 9, -140), red, M.Wood)
	part(temple, "ToriiR", V(2, 18, 2), at(12, 9, -140), red, M.Wood)
	part(temple, "ToriiTop", V(32, 2, 2), at(0, 18, -140), red, M.Wood)
	part(temple, "ToriiBar", V(28, 1.5, 1.5), at(0, 15, -140), C(40, 30, 30), M.Wood)
	-- Escaleras
	for i = 0, 9 do
		local hgt = 1.5 * (i + 1)
		part(temple, "Step" .. i, V(30, hgt, 3), at(0, hgt / 2, -150 - 3 * i - 1.5), C(190, 185, 180), M.Concrete)
	end
	part(temple, "Platform", V(60, 15, 60), at(0, 7.5, -210), C(190, 185, 180), M.Concrete)
	-- Edificio
	for _, x in ipairs({ -18, 18 }) do
		for _, z in ipairs({ -192, -210, -228 }) do
			part(temple, "Column", V(3, 14, 3), at(x, 22, z), red, M.Wood)
		end
	end
	part(temple, "BackWall", V(38, 14, 1), at(0, 22, -230), C(240, 230, 210), M.Wood)
	part(temple, "Roof", V(46, 2, 46), at(0, 30, -210), C(50, 50, 60), M.Slate)
	part(temple, "RoofTop", V(30, 3, 30), at(0, 32.5, -210), C(50, 50, 60), M.Slate)
	for _, x in ipairs({ -8, 8 }) do
		local lantern = part(temple, "Lantern", V(2, 3, 2), at(x, 26, -195), C(255, 170, 60), M.Neon, { CanCollide = false })
		local l = Instance.new("PointLight")
		l.Color = C(255, 170, 60)
		l.Range = 16
		l.Parent = lantern
	end
	-- Zona nevada detrás del templo
	part(temple, "Snow", V(44, 0.3, 40), at(20, 0.15, -262), C(245, 250, 255), M.Snow)
	local rng = Random.new(7)
	for _ = 1, 8 do
		local x = rng:NextNumber(2, 38)
		local z = rng:NextNumber(-278, -246)
		if (x - 20) ^ 2 + (z + 258) ^ 2 > 36 then
			part(temple, "Ice", V(1.5, rng:NextNumber(3, 6), 1.5),
				at(x, 2, z) * CFrame.Angles(rad(rng:NextNumber(-20, 20)), rad(rng:NextNumber(0, 90)), rad(rng:NextNumber(-20, 20))),
				C(160, 220, 255), M.Ice, { Transparency = 0.2 })
		end
	end
	sign(temple, "Templo ⬆", 10, -128, 0)
end

local function buildMountain(map)
	local mountain = folder(map, "Montaña")
	part(mountain, "Tier1", V(80, 20, 80), at(180, 10, -80), C(120, 110, 100), M.Rock)
	part(mountain, "Tier2", V(50, 20, 50), at(180, 30, -80), C(135, 125, 115), M.Rock)
	part(mountain, "Tier3", V(24, 20, 24), at(180, 50, -80), C(235, 240, 245), M.Snow)
	truss(mountain, 20, at(139, 10, -80))
	truss(mountain, 20, at(154, 30, -80))
	truss(mountain, 20, at(167, 50, -80))
	local flag = part(mountain, "FlagPole", V(0.5, 8, 0.5), at(186, 64, -74), C(200, 200, 200), M.Metal)
	part(mountain, "Flag", V(0.2, 2.5, 4), flag.CFrame * at(0, 2.5, 2), C(255, 60, 120), M.Fabric)
	sign(mountain, "Montaña: ¡escala!", 130, -60, -90)
end

local function buildBeach(map)
	local beach = folder(map, "Playa")
	part(beach, "Sand", V(240, 0.2, 90), at(0, 0.1, 195), C(240, 220, 160), M.Sand)
	part(beach, "Water", V(140, 1.2, 70), at(0, 0.6, 240), C(60, 150, 230), M.Glass, { Transparency = 0.35, CanCollide = false })
	part(beach, "Island", V(4, 24, 24), at(0, 0, 245) * CFrame.Angles(0, 0, rad(90)), C(240, 220, 160), M.Sand, { Shape = Enum.PartType.Cylinder })
	palm(beach, 7, 250)
	for _, p in ipairs({ { -60, 175 }, { -90, 200 }, { 85, 170 }, { 100, 205 } }) do
		palm(beach, p[1], p[2])
	end
	-- Barco de Taro
	part(beach, "Hull", V(9, 2, 18), at(55, 1, 190), C(130, 85, 50), M.WoodPlanks)
	part(beach, "Mast", V(0.8, 14, 0.8), at(55, 9, 196), C(110, 75, 45), M.Wood)
	part(beach, "Sail", V(7, 7, 0.2), at(55, 11, 196), C(250, 250, 245), M.Fabric, { CanCollide = false })
	sign(beach, "Playa", 12, 145, 180)
end

local function buildSky(map)
	local sky = folder(map, "Cielo")
	local cx, cz, r = 100, 100, 22
	for i = 1, 16 do
		local a = rad(i * 30)
		local y = 4 * i
		local color = Color3.fromHSV((i / 16) % 1, 0.45, 1)
		part(sky, "Plataforma" .. i, V(8, 1, 8), at(cx + math.cos(a) * r, y - 0.5, cz + math.sin(a) * r), color, M.Neon)
	end
	part(sky, "Nube", V(16, 2, 16), at(74, 67, 115), C(255, 255, 255), M.SmoothPlastic)
	local rng = Random.new(99)
	for _ = 1, 10 do
		local s = rng:NextNumber(4, 7)
		local a = rng:NextNumber(0, math.pi * 2)
		part(sky, "NubePuff", V(s, s, s), at(74 + math.cos(a) * 8, 65 + rng:NextNumber(-1, 0), 115 + math.sin(a) * 8),
			C(255, 255, 255), M.SmoothPlastic, { Shape = Enum.PartType.Ball, CanCollide = false })
	end
	sign(sky, "¿Hasta las nubes?", 124, 96, -90)
end

local function buildBounds(map)
	local bounds = folder(map, "Limites")
	local props = { Transparency = 1, CanQuery = false }
	part(bounds, "N", V(700, 200, 2), at(0, 100, -351), C(0, 0, 0), nil, props)
	part(bounds, "S", V(700, 200, 2), at(0, 100, 351), C(0, 0, 0), nil, props)
	part(bounds, "E", V(2, 200, 700), at(351, 100, 0), C(0, 0, 0), nil, props)
	part(bounds, "W", V(2, 200, 700), at(-351, 100, 0), C(0, 0, 0), nil, props)
end

local function setupLighting()
	Lighting.ClockTime = 14.5
	Lighting.Brightness = 2
	Lighting.OutdoorAmbient = C(140, 140, 150)
	if not Lighting:FindFirstChildOfClass("Atmosphere") then
		local atm = Instance.new("Atmosphere")
		atm.Density = 0.25
		atm.Color = C(200, 220, 255)
		atm.Decay = C(255, 200, 230)
		atm.Parent = Lighting
	end
end

function MapBuilder.Build()
	local map = Instance.new("Folder")
	map.Name = "Map"
	part(map, "Ground", V(700, 4, 700), at(0, -2, 0), C(100, 190, 90), M.Grass)
	buildTown(map)
	buildForest(map)
	buildTemple(map)
	buildMountain(map)
	buildBeach(map)
	buildSky(map)
	buildBounds(map)
	setupLighting()
	map.Parent = workspace
	return map
end

return MapBuilder
