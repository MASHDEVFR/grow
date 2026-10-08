-- Le monstre de chaque joueur : l'œuf éclot, le monstre suit le joueur, mange, grandit, mute et évolue.
-- Le serveur décide de tout. L'interface (MonsterHUD) lit les attributs posés sur le joueur :
-- MonsterStage, MonsterName, Rarity, RarityColor, Ability, Mutation, Level, Meals
local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Data = require(ServerStorage.MonsterData)
local spots = workspace:WaitForChild("Map"):WaitForChild("Nourriture")
local monstersFolder = workspace:WaitForChild("Monstres")
local fxFolder = Instance.new("Folder")
fxFolder.Name = "Fx"
fxFolder.Parent = workspace

-- Textures des tutoriels VFX (D:\ROBLOX_COMMUN\VFX_ANIMATION.md)
local TEX_DOTS = "rbxassetid://867619398"
local TEX_RING = "rbxassetid://16009567511"
local TEX_AURA = "rbxassetid://16172858603"

local BALL, CYL, BLOCK = Enum.PartType.Ball, Enum.PartType.Cylinder, Enum.PartType.Block
local UP = CFrame.Angles(0, 0, math.rad(90)) -- cylindre debout
local WHITE = Color3.new(1, 1, 1)
local DARK = Color3.fromRGB(20, 20, 30)

local states = {} -- [player] = état de son monstre

local function newPart(shape, size, color, material)
	local p = Instance.new("Part")
	p.Shape = shape
	p.Size = size
	p.Color = color
	p.Material = material or Enum.Material.SmoothPlastic
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	return p
end

-- Renvoie add(shape, size, color, offset, material) : pièce soudée à root, placée en coordonnées locales de root
local function addTo(model, root)
	return function(shape, size, color, offset, material)
		local p = newPart(shape, size, color, material)
		p.Massless = true
		p.CFrame = root.CFrame * offset
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = root
		weld.Part1 = p
		weld.Parent = p
		p.Parent = model
		return p
	end
end

local function particles(parent, props)
	local e = Instance.new("ParticleEmitter")
	e.LightEmission = 1
	e.LightInfluence = 0
	for k, v in pairs(props) do
		e[k] = v
	end
	e.Parent = parent
	return e
end

local function light(part, color)
	local l = Instance.new("PointLight")
	l.Color = color
	l.Range = 8
	l.Brightness = 2
	l.Parent = part
end

-- Rafale d'étincelles + onde de choc au sol (recettes des tutoriels)
local function burst(position, color, size)
	local holder = newPart(BLOCK, Vector3.one, color)
	holder.Anchored = true
	holder.Transparency = 1
	holder.CFrame = CFrame.new(position)
	holder.Parent = fxFolder
	local att = Instance.new("Attachment")
	att.Parent = holder
	particles(att, {
		Texture = TEX_DOTS, Color = ColorSequence.new(color), Enabled = false,
		Size = NumberSequence.new(0.5 * size, 0), Lifetime = NumberRange.new(0.4, 0.8),
		Speed = NumberRange.new(6 * size, 12 * size), SpreadAngle = Vector2.new(360, 360), Drag = 4,
	}):Emit(math.floor(15 * size) + 10)
	particles(att, {
		Texture = TEX_RING, Color = ColorSequence.new(color), Enabled = false,
		Orientation = Enum.ParticleOrientation.VelocityPerpendicular, EmissionDirection = Enum.NormalId.Top,
		Speed = NumberRange.new(0.01), Size = NumberSequence.new(size, 7 * size),
		Transparency = NumberSequence.new(0, 1), Lifetime = NumberRange.new(0.5), Rotation = NumberRange.new(-180, 180),
	}):Emit(2)
	Debris:AddItem(holder, 2)
end

-- Pièces en plus selon la forme (modèles provisoires en attendant ViralWorker).
-- Attribut Skin sur une pièce = elle prend la couleur du monstre (0 = telle quelle, 0.3 = plus sombre).
local EXTRAS = {}
function EXTRAS.Croc(add)
	local ivory = Color3.fromRGB(245, 235, 210)
	for _, x in ipairs({ -1, 1 }) do
		add(CYL, Vector3.new(0.9, 0.35, 0.35), ivory, CFrame.new(x * 0.6, 1.15, -0.1) * CFrame.Angles(0, 0, math.rad(90 - x * 30)))
		add(BLOCK, Vector3.new(0.2, 0.3, 0.2), WHITE, CFrame.new(x * 0.22, -0.35, -1.12))
	end
	add(CYL, Vector3.new(1.4, 0.45, 0.45), WHITE, CFrame.new(0, -0.3, 1.35) * CFrame.Angles(math.rad(-25), math.rad(90), 0)):SetAttribute("Skin", 0.2)
end
function EXTRAS.Spora(add, body)
	add(CYL, Vector3.new(0.6, 3.2, 3.2), Color3.fromRGB(150, 70, 220), CFrame.new(0, 1.15, 0) * UP)
	for _, s in ipairs({ { 0.7, 0.4 }, { -0.6, -0.5 }, { 0.1, 0.95 }, { -0.5, 0.6 } }) do
		add(BALL, Vector3.one * 0.5, WHITE, CFrame.new(s[1], 1.45, s[2]))
	end
	local att = Instance.new("Attachment")
	att.Position = Vector3.new(0, 1.5, 0)
	att.Parent = body
	particles(att, {
		Texture = TEX_DOTS, Color = ColorSequence.new(Color3.fromRGB(190, 120, 255)), Rate = 6,
		Size = NumberSequence.new(0.3, 0), Lifetime = NumberRange.new(1.5, 2.5), Speed = NumberRange.new(0.5, 1.5),
		SpreadAngle = Vector2.new(60, 60), Acceleration = Vector3.new(0, 0.5, 0),
	})
end
function EXTRAS.Voltik(add, body)
	local glow = Color3.fromRGB(255, 230, 80)
	for _, x in ipairs({ -1, 1 }) do
		add(CYL, Vector3.new(1.2, 0.15, 0.15), DARK, CFrame.new(x * 0.45, 1.6, 0) * CFrame.Angles(0, 0, math.rad(90 - x * 15)))
		light(add(BALL, Vector3.one * 0.45, glow, CFrame.new(x * 0.62, 2.2, 0), Enum.Material.Neon), glow)
	end
	local att = Instance.new("Attachment")
	att.Position = Vector3.new(0, 2.2, 0)
	att.Parent = body
	particles(att, {
		Texture = TEX_DOTS, Color = ColorSequence.new(glow), Rate = 5,
		Size = NumberSequence.new(0.3, 0), Lifetime = NumberRange.new(0.2, 0.4), Speed = NumberRange.new(2, 4),
		SpreadAngle = Vector2.new(360, 360),
	})
end
function EXTRAS.Chimere(add, body)
	EXTRAS.Croc(add, body)
	EXTRAS.Voltik(add, body)
	local att = Instance.new("Attachment")
	att.Parent = body
	particles(att, { -- aura visible de loin : la rareté se voit sans ouvrir de profil
		Texture = TEX_DOTS, Color = ColorSequence.new(Data.Rarities.Rare), Rate = 12,
		Size = NumberSequence.new(0.4, 0), Lifetime = NumberRange.new(1, 1.5), Speed = NumberRange.new(1, 2),
		SpreadAngle = Vector2.new(360, 360),
	})
end

local function tint(model, color)
	for _, p in ipairs(model:GetDescendants()) do
		local skin = p:IsA("BasePart") and p:GetAttribute("Skin")
		if skin then
			p.Color = color:Lerp(DARK, skin)
		end
	end
end

local function buildMonster(formId, color)
	local model = Instance.new("Model")
	local body = newPart(BALL, Vector3.one * 2.4, color)
	body.Name = "Corps"
	body.Anchored = true
	body:SetAttribute("Skin", 0)
	body.Parent = model
	model.PrimaryPart = body
	local add = addTo(model, body)
	for _, x in ipairs({ -1, 1 }) do
		add(BALL, Vector3.one * 0.7, WHITE, CFrame.new(x * 0.45, 0.35, -0.95))
		add(BALL, Vector3.one * 0.35, DARK, CFrame.new(x * 0.45, 0.35, -1.25))
		add(BALL, Vector3.one * 0.8, color, CFrame.new(x * 0.6, -1.05, -0.2)):SetAttribute("Skin", 0.3)
	end
	if EXTRAS[formId] then
		EXTRAS[formId](add, body)
	end
	tint(model, color)
	return model
end

-- Couleur = mélange des aliments mangés
local function colorOf(state)
	if state.stage == "Chimere" then
		return Color3.fromRGB(130, 220, 255)
	end
	if state.total == 0 then
		return Data.BaseColor
	end
	local r, g, b = 0, 0, 0
	for id, count in pairs(state.meals) do
		local c = Data.Foods[id].Color
		r += c.R * count
		g += c.G * count
		b += c.B * count
	end
	local mix = Color3.new(r / state.total, g / state.total, b / state.total)
	return Data.BaseColor:Lerp(mix, math.min(state.total / 10, 0.8))
end

local function updateLabel(player, state)
	local bb = state.model and state.model.PrimaryPart:FindFirstChild("Nom")
	if not bb then
		return
	end
	local form = Data.Forms[state.stage]
	bb.TextLabel.Text = ("%s de %s · Niv. %d"):format(form.Name, player.DisplayName, state.level)
	bb.TextLabel.TextColor3 = Data.Rarities[form.Rarity]
	bb.StudsOffsetWorldSpace = Vector3.new(0, state.model:GetExtentsSize().Y / 2 + 1, 0)
end

local function publish(player, state)
	local form = Data.Forms[state.stage]
	player:SetAttribute("MonsterName", form and form.Name or "Œuf")
	player:SetAttribute("Rarity", form and form.Rarity or "")
	player:SetAttribute("RarityColor", form and Data.Rarities[form.Rarity] or WHITE)
	player:SetAttribute("Ability", form and form.Ability or "")
	player:SetAttribute("Mutation", state.mutation)
	player:SetAttribute("Level", state.level)
	player:SetAttribute("Meals", state.total)
	player:SetAttribute("MonsterStage", state.stage) -- en dernier : l'interface réagit à ce changement
	updateLabel(player, state)
end

-- Place du monstre : derrière à droite du joueur, pieds au sol
local function updateOffset(state)
	if state.target then
		local s = state.scale
		state.target.Position = Vector3.new(1.5 + 1.3 * s, -state.rootHeight + 1.45 * s + state.float, 1.5 + s)
	end
end

local function link(player, state)
	local body = state.model and state.model.PrimaryPart
	if not body or not (state.target and state.target.Parent) then
		return
	end
	state.align.Attachment1 = state.target
	state.orient.Attachment1 = state.target
	updateOffset(state)
	body.Anchored = false
	body:SetNetworkOwner(player) -- déplacement fluide chez le joueur (purement visuel)
end

local function attach(player, state, character)
	local root = character and character:WaitForChild("HumanoidRootPart", 10)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid then
		return
	end
	if state.target then
		state.target:Destroy()
	end
	local target = Instance.new("Attachment")
	target.Name = "CibleMonstre"
	target.Parent = root
	state.target = target
	state.rootHeight = humanoid.HipHeight + root.Size.Y / 2
	link(player, state)
end

local function createModel(player, state, cf)
	if state.model then
		state.model:Destroy()
	end
	local model = buildMonster(state.stage, colorOf(state))
	model.Name = player.Name
	model:PivotTo(cf)
	model.Parent = monstersFolder
	model:ScaleTo(state.scale)
	local body = model.PrimaryPart
	local anchor = Instance.new("Attachment")
	anchor.Parent = body
	local align = Instance.new("AlignPosition")
	align.Attachment0 = anchor
	align.ApplyAtCenterOfMass = true
	align.MaxForce = 1e6
	align.MaxVelocity = 60
	align.Responsiveness = 12
	align.Parent = body
	local orient = Instance.new("AlignOrientation")
	orient.Attachment0 = anchor
	orient.MaxTorque = 1e6
	orient.Responsiveness = 15
	orient.Parent = body
	local bb = Instance.new("BillboardGui")
	bb.Name = "Nom"
	bb.Size = UDim2.fromOffset(240, 34)
	bb.MaxDistance = 90
	bb.LightInfluence = 0
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextStrokeTransparency = 0.4
	label.Parent = bb
	bb.Parent = body
	state.model, state.align, state.orient = model, align, orient
	updateLabel(player, state)
	link(player, state)
end

local function bounce(player, state)
	local model = state.model
	model:ScaleTo(state.scale * 1.15)
	task.wait(0.1)
	if model.Parent then
		model:ScaleTo(state.scale)
		updateOffset(state)
		updateLabel(player, state)
	end
end

-- Forme de la première évolution : l'aliment le plus mangé (égalité : le dernier mangé),
-- sauf si la Chimère sort (chance bien plus haute avec un régime équilibré).
local function chooseForm(state)
	local balanced = true
	for _, count in pairs(state.meals) do
		if count / state.total < Data.BalancedShare then
			balanced = false
		end
	end
	if math.random() < (balanced and Data.ChimereBalancedChance or Data.ChimereChance) then
		return "Chimere"
	end
	local best, bestCount = nil, -1
	for formId, form in pairs(Data.Forms) do
		local count = form.Food and state.meals[form.Food]
		if count and (count > bestCount or (count == bestCount and form.Food == state.lastFood)) then
			best, bestCount = formId, count
		end
	end
	return best
end

local function evolve(player, state)
	state.busy = true
	local formId = chooseForm(state)
	local rarityColor = Data.Rarities[Data.Forms[formId].Rarity]
	local body = state.model.PrimaryPart
	-- charge : le monstre s'élève, s'illumine, aura + étincelles
	local glow = Instance.new("Highlight")
	glow.FillColor = WHITE
	glow.OutlineColor = WHITE
	glow.FillTransparency = 1
	glow.OutlineTransparency = 1
	glow.Parent = state.model
	TweenService:Create(glow, TweenInfo.new(2.4), { FillTransparency = 0, OutlineTransparency = 0 }):Play()
	state.float = 2.5
	updateOffset(state)
	local att = Instance.new("Attachment")
	att.Parent = body
	particles(att, {
		Texture = TEX_AURA, FlipbookLayout = Enum.ParticleFlipbookLayout.Grid4x4, FlipbookMode = Enum.ParticleFlipbookMode.OneShot,
		Color = ColorSequence.new(colorOf(state)), Rate = 25, Lifetime = NumberRange.new(0.6, 0.9),
		Size = NumberSequence.new(3 * state.scale, 5 * state.scale), Transparency = NumberSequence.new(0.2, 1),
		Speed = NumberRange.new(1, 2), SpreadAngle = Vector2.new(360, 360), Rotation = NumberRange.new(-180, 180),
		LockedToPart = true,
	})
	particles(att, {
		Texture = TEX_DOTS, Color = ColorSequence.new(WHITE), Rate = 30, Lifetime = NumberRange.new(0.5, 0.6),
		Size = NumberSequence.new(0.4, 0), Speed = NumberRange.new(4, 8), SpreadAngle = Vector2.new(360, 360),
	})
	task.wait(2.6)
	-- éclosion de la nouvelle forme
	local cf = body.CFrame
	burst(cf.Position, rarityColor, 2)
	state.stage = formId
	state.float = 0
	createModel(player, state, cf)
	publish(player, state)
	local fade = Instance.new("Highlight")
	fade.FillColor = WHITE
	fade.FillTransparency = 0
	fade.Parent = state.model
	TweenService:Create(fade, TweenInfo.new(1.2), { FillTransparency = 1, OutlineTransparency = 1 }):Play()
	Debris:AddItem(fade, 1.3)
	state.busy = false
end

local function feed(player, foodId, item)
	local state = states[player]
	if not state or not state.model or state.busy or os.clock() - state.lastMeal < Data.MealCooldown then
		return false
	end
	state.lastMeal = os.clock()
	local food = Data.Foods[foodId]
	local body = state.model.PrimaryPart
	local fly = TweenService:Create(item.PrimaryPart, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { CFrame = body.CFrame })
	fly:Play()
	fly.Completed:Wait()
	item:Destroy()
	if states[player] ~= state then
		return true
	end
	state.meals[foodId] += 1
	state.total += 1
	state.lastFood = foodId
	state.level = 1 + state.total // Data.MealsPerLevel
	state.scale = math.min(1 + state.total * Data.GrowthPerMeal, Data.MaxScale)
	if state.stage == "Bouli" then
		state.mutation = math.min(state.mutation + food.Gain, 100)
	end
	tint(state.model, colorOf(state))
	burst(body.Position, food.Color, 0.6)
	publish(player, state)
	bounce(player, state)
	if state.mutation >= 100 and state.stage == "Bouli" then
		task.spawn(evolve, player, state)
	end
	return true
end

-- Aliments (modèles provisoires) : pièces posées au-dessus d'un Spot
local BONE = Color3.fromRGB(245, 240, 225)
local FOOD_PARTS = {
	Viande = function(add)
		add(BALL, Vector3.one * 1.3, Color3.fromRGB(170, 70, 45), CFrame.new(0, 0.8, 0))
		add(CYL, Vector3.new(1.3, 0.35, 0.35), BONE, CFrame.new(0.9, 1.05, 0) * CFrame.Angles(0, 0, math.rad(20)))
		add(BALL, Vector3.one * 0.5, BONE, CFrame.new(1.55, 1.27, 0.15))
		add(BALL, Vector3.one * 0.5, BONE, CFrame.new(1.55, 1.27, -0.15))
	end,
	Champignon = function(add)
		local spot = Color3.fromRGB(180, 255, 120)
		add(CYL, Vector3.new(0.9, 0.55, 0.55), BONE, CFrame.new(0, 0.45, 0) * UP)
		light(add(CYL, Vector3.new(0.45, 1.7, 1.7), Data.Foods.Champignon.Color, CFrame.new(0, 1, 0) * UP), Data.Foods.Champignon.Color)
		add(BALL, Vector3.one * 0.3, spot, CFrame.new(0.4, 1.22, 0.2), Enum.Material.Neon)
		add(BALL, Vector3.one * 0.3, spot, CFrame.new(-0.35, 1.22, -0.3), Enum.Material.Neon)
	end,
	Batterie = function(add)
		add(CYL, Vector3.new(0.4, 0.82, 0.82), DARK, CFrame.new(0, 0.2, 0) * UP)
		light(add(CYL, Vector3.new(1.1, 0.8, 0.8), Data.Foods.Batterie.Color, CFrame.new(0, 0.95, 0) * UP), Data.Foods.Batterie.Color)
		add(CYL, Vector3.new(0.2, 0.3, 0.3), Color3.fromRGB(190, 190, 200), CFrame.new(0, 1.6, 0) * UP, Enum.Material.Metal)
	end,
}

local function spawnFood(spot)
	local foodId = spot:GetAttribute("Food")
	local item = Instance.new("Model")
	item.Name = foodId
	local root = newPart(BLOCK, Vector3.new(1, 0.2, 1), WHITE)
	root.Transparency = 1
	root.Anchored = true
	root.CFrame = spot.CFrame * CFrame.new(0, spot.Size.Y / 2, 0)
	root.Parent = item
	item.PrimaryPart = root
	FOOD_PARTS[foodId](addTo(item, root))
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Nourrir"
	prompt.ObjectText = Data.Foods[foodId].Name
	prompt.HoldDuration = 0
	prompt.MaxActivationDistance = 10
	prompt.RequiresLineOfSight = false
	prompt.Parent = root
	item.Parent = spot
	prompt.Triggered:Connect(function(player)
		if not prompt.Enabled then
			return
		end
		prompt.Enabled = false
		if feed(player, foodId, item) then
			task.delay(Data.FoodRespawn, spawnFood, spot)
		else
			prompt.Enabled = true
		end
	end)
end

for _, spot in ipairs(spots:GetChildren()) do
	if spot:GetAttribute("Food") then
		spawnFood(spot)
	end
end

-- L'œuf apparaît devant le joueur, tremble trois fois, puis éclot
local function hatch(player, state, character)
	local root = character:WaitForChild("HumanoidRootPart")
	local humanoid = character:WaitForChild("Humanoid")
	task.wait(1.5)
	if not root.Parent then
		return
	end
	local ground = root.Position.Y - humanoid.HipHeight - root.Size.Y / 2
	local flat = Vector3.new(root.Position.X, ground, root.Position.Z)
	local pos = flat + (root.CFrame.LookVector * Vector3.new(1, 0, 1)).Unit * 7

	local eggModel = Instance.new("Model")
	local egg = newPart(BLOCK, Vector3.new(2.6, 3.2, 2.6), Color3.fromRGB(245, 235, 210))
	egg.Anchored = true
	egg.CFrame = CFrame.new(pos + Vector3.new(0, 1.6, 0))
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = egg
	egg.Parent = eggModel
	local add = addTo(eggModel, egg)
	for _, d in ipairs({ Vector3.new(0.6, 0.3, -0.74), Vector3.new(-0.7, -0.2, -0.68), Vector3.new(0.1, 0.7, 0.7), Vector3.new(-0.5, 0.5, 0.7), Vector3.new(0.8, -0.4, 0.4) }) do
		d = d.Unit
		add(BALL, Vector3.one * 0.7, Data.BaseColor, CFrame.new(1.25 * d.X, 1.55 * d.Y, 1.25 * d.Z))
	end
	eggModel.Parent = fxFolder

	local rest = egg.CFrame
	local pivot = CFrame.new(0, -1.6, 0) -- tremble autour de sa base
	for i = 1, 3 do
		local a = math.rad(8 + i * 6)
		for _, s in ipairs({ 1, -1, 0 }) do
			local tw = TweenService:Create(egg, TweenInfo.new(0.12), { CFrame = rest * pivot * CFrame.Angles(0, 0, a * s) * pivot:Inverse() })
			tw:Play()
			tw.Completed:Wait()
		end
		burst(rest.Position, WHITE, 0.4)
		task.wait(0.6)
	end
	eggModel:Destroy()
	if not player.Parent then
		return
	end
	burst(pos + Vector3.new(0, 1.5, 0), Data.BaseColor, 1.2)
	state.stage = "Bouli"
	createModel(player, state, CFrame.lookAt(pos + Vector3.new(0, 1.45, 0), Vector3.new(flat.X, pos.Y + 1.45, flat.Z)))
	attach(player, state, player.Character)
	publish(player, state)
	bounce(player, state)
end

local function onCharacter(player, character)
	local state = states[player]
	if state then
		attach(player, state, character)
		return
	end
	state = { meals = {}, total = 0, mutation = 0, level = 1, scale = 1, float = 0, lastMeal = 0, stage = "Oeuf" }
	for id in pairs(Data.Foods) do
		state.meals[id] = 0
	end
	states[player] = state
	publish(player, state)
	hatch(player, state, character)
end

local function onPlayer(player)
	player.CharacterAdded:Connect(function(character)
		onCharacter(player, character)
	end)
	player.CharacterRemoving:Connect(function()
		local state = states[player]
		local body = state and state.model and state.model.PrimaryPart
		if body then
			body.Anchored = true -- sinon il tombe sans rien pour le tenir
		end
	end)
	if player.Character then
		onCharacter(player, player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(onPlayer, player)
end
Players.PlayerRemoving:Connect(function(player)
	local state = states[player]
	if state and state.model then
		state.model:Destroy()
	end
	states[player] = nil
end)
