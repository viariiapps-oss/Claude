-- CharacterBuilder (ModuleScript en ServerScriptService.FindTheAnimes)
-- Construye un personaje estilo anime con bloques (cabeza grande, ojos
-- grandes, pelo y accesorios), o usa un modelo propio de
-- ServerStorage.AnimeModels si existe uno con el mismo nombre que el id.

local ServerStorage = game:GetService("ServerStorage")

local CharacterBuilder = {}

local BASE_SCALE = 1.5
local DARK = Color3.fromRGB(35, 30, 40)
local METAL = Color3.fromRGB(200, 205, 215)
local WOOD = Color3.fromRGB(120, 80, 45)
local rad = math.rad

local function newPart(model, name, size, cframe, color, opts)
	local p = Instance.new("Part")
	p.Name = name
	if opts.shape then
		p.Shape = opts.shape
	end
	p.Size = size
	p.CFrame = cframe
	p.Color = color
	p.Material = opts.material or Enum.Material.SmoothPlastic
	p.Anchored = true
	p.CanCollide = opts.collide == true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = model
	return p
end

local function frame(parent, size, pos, color, cornerScale)
	local f = Instance.new("Frame")
	f.Size = size
	f.Position = pos
	f.BackgroundColor3 = color
	f.BorderSizePixel = 0
	if cornerScale then
		local c = Instance.new("UICorner")
		c.CornerRadius = UDim.new(cornerScale, 0)
		c.Parent = f
	end
	f.Parent = parent
	return f
end

-- Cara anime: ojos grandes con brillo, rubor y boca pequeña
local function addFace(head, eyeColor)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "Face"
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	gui.CanvasSize = Vector2.new(200, 200)
	gui.LightInfluence = 0
	gui.Parent = head

	for _, x in ipairs({ 0.2, 0.6 }) do
		local white = frame(gui, UDim2.new(0.2, 0, 0.3, 0), UDim2.new(x, 0, 0.36, 0), Color3.new(1, 1, 1), 0.4)
		local iris = frame(white, UDim2.new(0.8, 0, 0.75, 0), UDim2.new(0.1, 0, 0.22, 0), eyeColor, 0.5)
		frame(iris, UDim2.new(0.45, 0, 0.45, 0), UDim2.new(0.275, 0, 0.32, 0), DARK, 0.5)
		frame(iris, UDim2.new(0.32, 0, 0.27, 0), UDim2.new(0.12, 0, 0.1, 0), Color3.new(1, 1, 1), 0.5)
		frame(white, UDim2.new(1.1, 0, 0.12, 0), UDim2.new(-0.05, 0, -0.04, 0), DARK, 0.5)
	end

	for _, x in ipairs({ 0.12, 0.72 }) do
		local blush = frame(gui, UDim2.new(0.16, 0, 0.06, 0), UDim2.new(x, 0, 0.7, 0), Color3.fromRGB(255, 130, 150), 0.5)
		blush.BackgroundTransparency = 0.4
	end

	frame(gui, UDim2.new(0.1, 0, 0.035, 0), UDim2.new(0.45, 0, 0.8, 0), Color3.fromRGB(150, 60, 60), 0.5)
end

local function buildBlocky(def, root)
	local s = BASE_SCALE * (def.scale or 1)
	local model = Instance.new("Model")
	model.Name = def.id

	local accent = def.accent or Color3.new(1, 1, 1)

	local function add(name, size, offset, color, opts)
		opts = opts or {}
		local cf = root * CFrame.new(offset * s)
		if opts.rot then
			cf = cf * opts.rot
		end
		return newPart(model, name, size * s, cf, color, opts)
	end

	local V = Vector3.new
	local solid = { collide = true }

	-- Cuerpo (pies en y = 0, mirando hacia -Z)
	add("LeftLeg", V(0.9, 2, 0.9), V(-0.5, 1, 0), def.outfit2, solid)
	add("RightLeg", V(0.9, 2, 0.9), V(0.5, 1, 0), def.outfit2, solid)
	add("LeftShoe", V(0.95, 0.4, 1.1), V(-0.5, 0.2, -0.05), DARK)
	add("RightShoe", V(0.95, 0.4, 1.1), V(0.5, 0.2, -0.05), DARK)
	add("Torso", V(2, 2, 1), V(0, 3, 0), def.outfit, solid)
	add("Belt", V(2.05, 0.3, 1.05), V(0, 2.15, 0), accent)
	add("LeftArm", V(0.8, 2, 0.8), V(-1.4, 3, 0), def.outfit)
	add("RightArm", V(0.8, 2, 0.8), V(1.4, 3, 0), def.outfit)
	add("LeftHand", V(0.8, 0.5, 0.8), V(-1.4, 1.75, 0), def.skin)
	add("RightHand", V(0.8, 0.5, 0.8), V(1.4, 1.75, 0), def.skin)
	local head = add("Head", V(1.8, 1.8, 1.8), V(0, 4.9, 0), def.skin, solid)
	addFace(head, def.eyes)

	-- Pelo
	local style = def.hairStyle or "short"
	local hair = def.hair
	if style ~= "none" then
		add("HairTop", V(1.95, 0.6, 1.95), V(0, 5.75, 0.05), hair)
		add("HairBack", V(1.95, 1.4, 0.4), V(0, 5.2, 0.85), hair)
		add("Bangs", V(1.95, 0.4, 0.25), V(0, 5.55, -0.95), hair)
		add("SideL", V(0.25, 1.0, 1.6), V(-0.98, 5.2, 0.15), hair)
		add("SideR", V(0.25, 1.0, 1.6), V(0.98, 5.2, 0.15), hair)
	end
	if style == "spiky" then
		add("Spike1", V(0.6, 1.4, 0.6), V(0, 6.4, 0), hair)
		add("Spike2", V(0.6, 1.4, 0.6), V(-0.6, 6.2, 0.2), hair, { rot = CFrame.Angles(0, 0, rad(30)) })
		add("Spike3", V(0.6, 1.4, 0.6), V(0.6, 6.2, 0.2), hair, { rot = CFrame.Angles(0, 0, rad(-30)) })
		add("Spike4", V(0.6, 1.4, 0.6), V(0, 6.1, 0.65), hair, { rot = CFrame.Angles(rad(35), 0, 0) })
		add("Spike5", V(0.6, 1.2, 0.6), V(-0.3, 6.05, -0.45), hair, { rot = CFrame.Angles(rad(-25), 0, 0) })
	elseif style == "long" then
		add("LongBack", V(1.95, 3.2, 0.45), V(0, 4.3, 0.9), hair)
		add("LongL", V(0.3, 2.4, 1.4), V(-1.0, 4.4, 0.2), hair)
		add("LongR", V(0.3, 2.4, 1.4), V(1.0, 4.4, 0.2), hair)
	elseif style == "twintails" then
		add("TailL", V(0.6, 2.6, 0.6), V(-1.3, 4.4, 0.5), hair, { rot = CFrame.Angles(0, 0, rad(-10)) })
		add("TailR", V(0.6, 2.6, 0.6), V(1.3, 4.4, 0.5), hair, { rot = CFrame.Angles(0, 0, rad(10)) })
		add("TieL", V(0.45, 0.45, 0.45), V(-1.15, 5.7, 0.5), accent, { shape = Enum.PartType.Ball })
		add("TieR", V(0.45, 0.45, 0.45), V(1.15, 5.7, 0.5), accent, { shape = Enum.PartType.Ball })
	elseif style == "ponytail" then
		add("Ponytail", V(0.6, 2.2, 0.6), V(0, 4.8, 1.3), hair, { rot = CFrame.Angles(rad(25), 0, 0) })
	elseif style == "bun" then
		add("Bun", V(1, 1, 1), V(0, 6.3, 0.6), hair, { shape = Enum.PartType.Ball })
	end

	-- Accesorios
	for _, acc in ipairs(def.accessories or {}) do
		if acc == "sword" then
			add("Blade", V(0.2, 3, 0.45), V(0.5, 3.6, 0.75), METAL, { rot = CFrame.Angles(0, 0, rad(35)), material = Enum.Material.Metal })
			add("Hilt", V(0.25, 0.8, 0.25), V(-0.58, 5.1, 0.8), accent, { rot = CFrame.Angles(0, 0, rad(35)) })
		elseif acc == "cape" then
			add("Cape", V(2.1, 3.4, 0.15), V(0, 2.6, 0.62), accent, { material = Enum.Material.Fabric })
		elseif acc == "staff" then
			add("Staff", V(0.2, 4.2, 0.2), V(1.85, 2.6, -0.3), WOOD)
			add("Orb", V(0.7, 0.7, 0.7), V(1.85, 4.9, -0.3), accent, { shape = Enum.PartType.Ball, material = Enum.Material.Neon })
		elseif acc == "headband" then
			add("Headband", V(1.9, 0.3, 1.9), V(0, 5.3, 0), accent)
			add("Plate", V(0.8, 0.3, 0.08), V(0, 5.3, -0.97), METAL, { material = Enum.Material.Metal })
		elseif acc == "mask" then
			add("Mask", V(1.85, 0.5, 0.1), V(0, 4.4, -0.93), DARK)
		elseif acc == "piratehat" then
			add("HatBrim", V(2.5, 0.25, 2.5), V(0, 5.95, 0), Color3.fromRGB(30, 30, 30))
			add("HatTop", V(1.7, 0.8, 1.7), V(0, 6.45, 0), Color3.fromRGB(30, 30, 30))
			add("HatBand", V(1.75, 0.2, 1.75), V(0, 6.15, 0), Color3.fromRGB(220, 40, 40))
		elseif acc == "gloves" then
			add("GloveL", V(1.1, 0.9, 1.1), V(-1.4, 1.8, 0), Color3.fromRGB(220, 30, 30))
			add("GloveR", V(1.1, 0.9, 1.1), V(1.4, 1.8, 0), Color3.fromRGB(220, 30, 30))
		elseif acc == "wings" then
			add("WingL", V(0.15, 2.4, 1.8), V(-0.9, 3.6, 1.1), accent, { rot = CFrame.Angles(0, rad(-35), 0), material = Enum.Material.Neon })
			add("WingR", V(0.15, 2.4, 1.8), V(0.9, 3.6, 1.1), accent, { rot = CFrame.Angles(0, rad(35), 0), material = Enum.Material.Neon })
		elseif acc == "halo" then
			add("Halo", V(0.15, 1.6, 1.6), V(0, 6.9, 0), Color3.fromRGB(255, 230, 120), {
				shape = Enum.PartType.Cylinder,
				rot = CFrame.Angles(0, 0, rad(90)),
				material = Enum.Material.Neon,
			})
		elseif acc == "horns" then
			add("HornL", V(0.25, 0.8, 0.25), V(-0.6, 6.1, -0.2), DARK, { rot = CFrame.Angles(0, 0, rad(20)) })
			add("HornR", V(0.25, 0.8, 0.25), V(0.6, 6.1, -0.2), DARK, { rot = CFrame.Angles(0, 0, rad(-20)) })
		elseif acc == "crown" then
			add("Crown", V(1.3, 0.45, 1.3), V(0, 6.2, 0), accent, { material = Enum.Material.Neon })
		elseif acc == "scarf" then
			add("Scarf", V(2.1, 0.45, 1.25), V(0, 4.05, 0), accent, { material = Enum.Material.Fabric })
			add("ScarfTail", V(0.5, 1.6, 0.15), V(0.5, 3.3, 0.65), accent, { material = Enum.Material.Fabric })
		elseif acc == "antenna" then
			add("Antenna", V(0.15, 0.8, 0.15), V(0, 6.2, 0), METAL)
			add("AntennaTip", V(0.45, 0.45, 0.45), V(0, 6.7, 0), accent, { shape = Enum.PartType.Ball, material = Enum.Material.Neon })
		elseif acc == "ears" then
			add("EarL", V(0.5, 0.8, 0.3), V(-0.6, 6.15, 0), def.hair, { rot = CFrame.Angles(0, 0, rad(15)) })
			add("EarR", V(0.5, 0.8, 0.3), V(0.6, 6.15, 0), def.hair, { rot = CFrame.Angles(0, 0, rad(-15)) })
		elseif acc == "tail" then
			add("Tail", V(0.45, 0.45, 1.8), V(0, 1.9, 1.2), def.hair, { rot = CFrame.Angles(rad(-30), 0, 0) })
		elseif acc == "headset" then
			add("PhoneL", V(0.3, 0.7, 0.7), V(-1.0, 5.0, 0), accent)
			add("PhoneR", V(0.3, 0.7, 0.7), V(1.0, 5.0, 0), accent)
			add("Mic", V(0.1, 0.1, 0.9), V(-0.9, 4.5, -0.5), DARK)
		end
	end

	return model, s
end

local function useCustomModel(def, root)
	local folder = ServerStorage:FindFirstChild("AnimeModels")
	local template = folder and folder:FindFirstChild(def.id)
	if not template or not template:IsA("Model") then
		return nil
	end
	local model = template:Clone()
	model.Name = def.id
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BaseScript") then
			d:Destroy()
		elseif d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	model:PivotTo(root)
	-- Apoya el modelo sobre el suelo
	local cf, size = model:GetBoundingBox()
	local bottom = cf.Position.Y - size.Y / 2
	model:PivotTo(model:GetPivot() + Vector3.new(0, root.Position.Y - bottom, 0))
	return model
end

-- Crea el personaje con su zona de detección (Hitbox), aviso de proximidad,
-- luz y destellos del color de su rareza.
function CharacterBuilder.Build(def, root, rarityColor, parent)
	local model = useCustomModel(def, root)
	local hitboxCFrame, hitboxSize
	if model then
		hitboxCFrame, hitboxSize = model:GetBoundingBox()
		hitboxSize = hitboxSize + Vector3.new(1, 1, 1)
	else
		local s
		model, s = buildBlocky(def, root)
		hitboxSize = Vector3.new(4, 7.5, 3) * s
		hitboxCFrame = root * CFrame.new(0, 3.6 * s, 0)
	end

	local hitbox = Instance.new("Part")
	hitbox.Name = "Hitbox"
	hitbox.Size = hitboxSize
	hitbox.CFrame = hitboxCFrame
	hitbox.Transparency = 1
	hitbox.Anchored = true
	hitbox.CanCollide = false
	hitbox.CanQuery = false
	hitbox.Parent = model
	model.PrimaryPart = hitbox

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "¡Encontrar!"
	prompt.ObjectText = "???"
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 12
	prompt.RequiresLineOfSight = false
	prompt.KeyboardKeyCode = Enum.KeyCode.E
	prompt.Parent = hitbox

	local light = Instance.new("PointLight")
	light.Color = rarityColor
	light.Range = 10
	light.Brightness = 1.2
	light.Parent = hitbox

	local sparkles = Instance.new("ParticleEmitter")
	sparkles.Color = ColorSequence.new(rarityColor)
	sparkles.LightEmission = 1
	sparkles.Rate = 4
	sparkles.Lifetime = NumberRange.new(1, 2)
	sparkles.Speed = NumberRange.new(1, 2)
	sparkles.SpreadAngle = Vector2.new(180, 180)
	sparkles.Size = NumberSequence.new(0.35)
	sparkles.Transparency = NumberSequence.new(0, 1)
	sparkles.Parent = hitbox

	model:SetAttribute("Rarity", def.rarity)
	model.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	model.Parent = parent
	return model, hitbox, prompt
end

return CharacterBuilder
