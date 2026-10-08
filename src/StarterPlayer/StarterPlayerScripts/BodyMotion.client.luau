-- Mouvement du corps (idée du système « Dynamic Animations », refait pour R15) :
-- le haut du corps penche selon la vitesse (plus en sprint) et dans les virages,
-- la tête et le buste suivent la caméra. Anime TOUS les personnages R15 visibles :
-- le regard des autres arrive par l'attribut "Regard" de leur personnage (posé par MovementService).
-- Ne touche qu'au décalage de Waist et Neck (C0 d'un Motor6D, ou Attachment0.CFrame d'une AnimationConstraint,
-- le nouveau type d'articulation des avatars) : les animations (Transform) continuent de jouer par-dessus.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local lookRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Regard")

local LEAN_FORWARD = math.rad(10) -- penché vers l'avant à vitesse 16 (proportionnel : plus en sprint)
local LEAN_MAX = math.rad(20)
local LEAN_SIDE = math.rad(8) -- penché en se déplaçant sur le côté
local BANK = 0.03 -- penché dans les virages (vitesse de rotation × vitesse)
local BANK_MAX = math.rad(15)
local HEAD_YAW_MAX, HEAD_PITCH_MAX = math.rad(70), math.rad(40)
local TORSO_SHARE = 0.3 -- part de la rotation vers la caméra prise par le buste (le reste par la tête)
local SMOOTH = 10

local rigs = {} -- [personnage] = { waist = réglage, neck = réglage } ; réglage = { joint, obj, prop, base, last }

-- Ce qu'on fait tourner pour une articulation : le C0 d'un Motor6D, ou le CFrame de l'Attachment0 d'une AnimationConstraint
local function offsetOf(joint)
	if joint and joint:IsA("Motor6D") then
		return { joint = joint, obj = joint, prop = "C0", base = joint.C0 }
	elseif joint and joint:IsA("AnimationConstraint") and joint.Attachment0 then
		return { joint = joint, obj = joint.Attachment0, prop = "CFrame", base = joint.Attachment0.CFrame }
	end
	return nil
end

-- L'apparence du joueur est appliquée par le serveur APRÈS l'apparition (R15Characters) : elle peut remplacer
-- les articulations ou changer leur position de repos. On repart alors des nouvelles.
local function intact(rig, character)
	for _, o in { rig.waist, rig.neck } do
		if not o.joint:IsDescendantOf(character) or (o.prop == "CFrame" and o.joint.Attachment0 ~= o.obj) then
			return false
		end
	end
	return true
end

-- Tourne l'articulation vers base * rotation, en douceur. Si quelqu'un d'autre a changé sa valeur
-- depuis notre dernier passage (nouvelle taille d'avatar…), cette valeur devient la nouvelle base.
local function drive(o, rotation, alpha)
	local current = o.obj[o.prop]
	if o.last and not current:FuzzyEq(o.last, 1e-4) then
		o.base = current
	end
	o.last = current:Lerp(o.base * rotation, alpha)
	o.obj[o.prop] = o.last
end

local function rigOf(character)
	local rig = rigs[character]
	if rig and intact(rig, character) then
		return rig
	end
	local upper = character:FindFirstChild("UpperTorso")
	local head = character:FindFirstChild("Head")
	local waist = offsetOf(upper and upper:FindFirstChild("Waist"))
	local neck = offsetOf(head and head:FindFirstChild("Neck"))
	if not (waist and neck) then
		return nil -- pas un R15 complet (ou pas encore chargé)
	end
	rig = { waist = waist, neck = neck }
	rigs[character] = rig
	return rig
end

local lastSent, lastLook = 0, Vector3.zero

RunService.RenderStepped:Connect(function(dt)
	local alpha = 1 - math.exp(-SMOOTH * dt)
	for character in pairs(rigs) do
		if not character.Parent then
			rigs[character] = nil
		end
	end

	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local rig = root and humanoid and humanoid.Health > 0 and rigOf(character)
		if rig then
			local look
			if other == player then
				look = root.CFrame:VectorToObjectSpace(camera.CFrame.LookVector)
				local now = os.clock()
				if now - lastSent > 0.15 and (look - lastLook).Magnitude > 0.05 then
					lastSent, lastLook = now, look
					lookRemote:FireServer(look)
				end
			else
				look = character:GetAttribute("Regard") or Vector3.new(0, 0, -1)
			end

			-- Penché : vers l'avant selon la vitesse, sur le côté selon le pas de côté et les virages
			local vel = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
			local flatSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
			local pitchLean = math.clamp((vel.Z / 16) * LEAN_FORWARD, -LEAN_MAX, LEAN_MAX)
			local roll = math.clamp(root.AssemblyAngularVelocity.Y * (flatSpeed / 16) * BANK - (vel.X / 16) * LEAN_SIDE, -BANK_MAX, BANK_MAX)

			-- Regard : la tête (et un peu le buste) tourne vers où regarde la caméra,
			-- sauf si la caméra fait face au personnage (on ne se dévisse pas le cou)
			local facing = math.clamp((-look.Z + 0.3) / 0.6, 0, 1)
			local yaw = math.clamp(math.atan2(-look.X, -look.Z), -HEAD_YAW_MAX, HEAD_YAW_MAX) * facing
			local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) * 0.6, -HEAD_PITCH_MAX, HEAD_PITCH_MAX) * facing

			-- Arme en main : WeaponAnimations pilote le haut du corps, on revient en douceur à la position de repos
			local tool = character:FindFirstChildOfClass("Tool")
			if tool and (tool.Name == "EpeeTest" or tool.Name == "Arc") then
				drive(rig.waist, CFrame.identity, alpha)
				drive(rig.neck, CFrame.identity, alpha)
				continue
			end
			drive(rig.waist, CFrame.Angles(pitchLean + pitch * TORSO_SHARE, yaw * TORSO_SHARE, roll), alpha)
			drive(rig.neck, CFrame.Angles(pitch * (1 - TORSO_SHARE), yaw * (1 - TORSO_SHARE), 0), alpha)
		end
	end
end)
