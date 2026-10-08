-- Bruits de pas réalistes et poussière au départ du sprint, pour TOUS les personnages visibles.
-- Pas : un son à chaque foulée (selon la distance parcourue, foulées plus longues en sprint), choisi selon le sol
-- sous les pieds (herbe, terre, pierre), hauteur et volume légèrement au hasard, son 3D (on entend les autres de près).
-- Le son de course par défaut de Roblox ("Running") est coupé.
-- Poussière : petite bouffée de « Smoke-01 » (bibliothèque VFX de l'utilisateur) quand l'attribut "SprintActif" s'allume.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ContentProvider = game:GetService("ContentProvider")
local Debris = game:GetService("Debris")

-- Sons publics vérifiés (chargement testé). Sons « SCP » écartés : licence CC BY-SA à créditer.
local STEPS = {
	herbe = { 106672010112184, 82667401006591, 83714302625470, 116116590426843 },
	terre = { 134689890007261, 103618082465130, 85098154840446 },
	pierre = { 74239800648464 },
}
local MATERIAL = {
	[Enum.Material.Grass] = "herbe", [Enum.Material.LeafyGrass] = "herbe",
	[Enum.Material.Ground] = "terre", [Enum.Material.Mud] = "terre", [Enum.Material.Sand] = "terre", [Enum.Material.Snow] = "terre",
}
local WALK_STRIDE = 5.3 -- studs entre deux pas à vitesse 16
local SPRINT_STRIDE_PER_SPEED = 0.14 -- foulée plus longue au-delà de 16 (≈ 7 studs à 28)

local templates = {}
for _, list in pairs(STEPS) do
	for _, id in ipairs(list) do
		local s = Instance.new("Sound")
		s.SoundId = "rbxassetid://" .. id
		s.RollOffMinDistance = 6
		s.RollOffMaxDistance = 80
		templates[id] = s
	end
end
task.spawn(function()
	local list = {}
	for _, s in pairs(templates) do
		table.insert(list, s)
	end
	ContentProvider:PreloadAsync(list)
end)

local rng = Random.new()
local function playStep(root, material, speed)
	local set = STEPS[MATERIAL[material] or "pierre"]
	local s = templates[set[rng:NextInteger(1, #set)]]:Clone()
	s.Volume = (speed > 20 and 0.65 or 0.45) * rng:NextNumber(0.85, 1.1)
	s.PlaybackSpeed = rng:NextNumber(0.9, 1.1)
	s.Parent = root
	s:Play()
	Debris:AddItem(s, 2)
end

-- Poussière : émetteurs de Smoke-01 réglés en petite bouffée couleur terre
local dustEmitters = {}
local smoke = ReplicatedStorage:WaitForChild("VFX"):WaitForChild("Fumee"):WaitForChild("Smoke-01")
for _, e in ipairs(smoke:GetDescendants()) do
	if e:IsA("ParticleEmitter") then
		local c = e:Clone()
		c.Enabled = false
		c.Color = ColorSequence.new(Color3.fromRGB(170, 145, 115))
		c.Speed = NumberRange.new(4, 9)
		c.SpreadAngle = Vector2.new(70, 70)
		c.Drag = 4
		c.Acceleration = Vector3.new(0, 2, 0)
		c.Lifetime = NumberRange.new(0.5, 0.9)
		table.insert(dustEmitters, c)
	end
end

local function dust(root, groundY)
	local holder = Instance.new("Part")
	holder.Anchored, holder.CanCollide, holder.CanQuery, holder.CanTouch = true, false, false, false
	holder.Transparency = 1
	holder.Size = Vector3.one
	holder.CFrame = CFrame.new(root.Position.X, groundY + 0.3, root.Position.Z)
	holder.Parent = workspace
	local att = Instance.new("Attachment")
	att.Parent = holder
	for _, e in ipairs(dustEmitters) do
		local c = e:Clone()
		c.Parent = att
		c:Emit(6)
	end
	Debris:AddItem(holder, 2)
end

-- Sol sous un personnage (rayon vers le bas) : matériau et hauteur, ou nil s'il est en l'air
local rayParams = RaycastParams.new()
rayParams.FilterType = Enum.RaycastFilterType.Exclude
local function groundUnder(character, root, humanoid)
	rayParams.FilterDescendantsInstances = { character }
	local reach = humanoid.HipHeight + root.Size.Y / 2 + 1.5
	local hit = workspace:Raycast(root.Position, Vector3.new(0, -reach, 0), rayParams)
	if hit then
		return hit.Material, hit.Position.Y
	end
	return nil
end

local tracked = {} -- [personnage] = { lastPos, dist, inAir }

local function muteDefaultRunning(root)
	local function mute(s)
		if s:IsA("Sound") and s.Name == "Running" then
			s.Volume = 0
		end
	end
	for _, s in ipairs(root:GetChildren()) do
		mute(s)
	end
	root.ChildAdded:Connect(mute)
end

RunService.Heartbeat:Connect(function()
	for character in pairs(tracked) do
		if not character.Parent then
			tracked[character] = nil
		end
	end
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and root and humanoid.Health > 0 then
			local t = tracked[character]
			if not t then
				t = { lastPos = root.Position, dist = 0, inAir = false }
				tracked[character] = t
				muteDefaultRunning(root)
			end
			local pos = root.Position
			local delta = Vector3.new(pos.X - t.lastPos.X, 0, pos.Z - t.lastPos.Z).Magnitude
			t.lastPos = pos
			local material = groundUnder(character, root, humanoid)
			if material then
				local speed = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z).Magnitude
				if t.inAir then
					playStep(root, material, speed) -- réception d'un saut
					t.dist = 0
				elseif delta < 10 then -- au-delà : téléportation, pas un pas
					t.dist += delta
					if t.dist >= WALK_STRIDE + math.max(0, speed - 16) * SPRINT_STRIDE_PER_SPEED then
						t.dist = 0
						playStep(root, material, speed)
					end
				end
			end
			t.inAir = material == nil
		end
	end
end)

local function watchSprint(player)
	player:GetAttributeChangedSignal("SprintActif"):Connect(function()
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if player:GetAttribute("SprintActif") and humanoid and root then
			local material, groundY = groundUnder(character, root, humanoid)
			if material then
				dust(root, groundY)
			end
		end
	end)
end
Players.PlayerAdded:Connect(watchSprint)
for _, player in ipairs(Players:GetPlayers()) do
	watchSprint(player)
end
