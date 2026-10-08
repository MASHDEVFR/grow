-- Vitesse des joueurs, calculée à UN seul endroit (sprint + endurance aujourd'hui ; plus tard : porter un œuf…).
-- Le client demande seulement "je veux sprinter / j'arrête" ; le serveur décide si le sprint est réellement actif :
-- il faut avancer (pas de sprint en arrière) et avoir de l'endurance. Attributs publiés sur le joueur :
-- "Endurance" (0..100, pour la barre verte) et "SprintActif" (pour la poussière au départ du sprint).
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local WALK_SPEED = 16
local SPRINT_SPEED = 22
local STAMINA_MAX = 100
local DRAIN = 10 -- pack : 10 secondes de sprint
local REGEN = 20 -- endurance regagnée par seconde au repos
local REGEN_DELAY = 1 -- secondes sans sprinter avant de récupérer
local RECOVER = 25 -- à bout de souffle : on ne peut resprinter qu'après être remonté à cette valeur
local TICK = 0.1

-- Sprint (client -> serveur) : argument true (commence) ou false (arrête)
local sprint = Instance.new("RemoteEvent")
sprint.Name = "Sprint"
sprint.Parent = ReplicatedStorage:WaitForChild("Remotes")

-- Regard (client -> serveur, ~7 fois/s) : direction de la caméra dans le repère du personnage (Vector3).
-- Recopiée dans l'attribut "Regard" du personnage pour que les autres joueurs voient sa tête tourner (BodyMotion).
local look = Instance.new("RemoteEvent")
look.Name = "Regard"
look.Parent = ReplicatedStorage.Remotes
local lastLook = {}

look.OnServerEvent:Connect(function(player, dir)
	if typeof(dir) ~= "Vector3" then
		return
	end
	local m = dir.Magnitude
	if m ~= m or m == math.huge or m < 0.01 then -- NaN, infini ou nul
		return
	end
	local now = os.clock()
	if now - (lastLook[player] or 0) < 0.1 then
		return
	end
	lastLook[player] = now
	if player.Character then
		player.Character:SetAttribute("Regard", dir.Unit)
	end
end)
Players.PlayerRemoving:Connect(function(player)
	lastLook[player] = nil
end)

local stamina = {} -- [joueur] = { value, exhausted, lastSprint }
Players.PlayerRemoving:Connect(function(player)
	stamina[player] = nil
end)

sprint.OnServerEvent:Connect(function(player, on)
	if typeof(on) ~= "boolean" then
		return
	end
	player:SetAttribute("Sprinting", on) -- intention seulement ; la boucle ci-dessous décide
end)

task.spawn(function()
	while true do
		task.wait(TICK)
		local now = os.clock()
		for player, s in pairs(stamina) do
			local character = player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and root then
				-- vitesse réelle (MoveDirection n'est connue que du joueur, pas du serveur)
				local vel = root.AssemblyLinearVelocity
				local flat = Vector3.new(vel.X, 0, vel.Z)
				local forward = flat.Magnitude > 2 and flat.Unit:Dot(root.CFrame.LookVector) > 0.3 -- pas de sprint en arrière
				local aiming = character:GetAttribute("BowAiming") == true
				local stunned=(character:GetAttribute("StunUntil") or 0)>now
				local blocking=character:GetAttribute("Blocking")==true
				local active = humanoid.Health > 0 and not stunned and not blocking and not aiming and player:GetAttribute("Sprinting") == true and forward and not s.exhausted and s.value > 0
				if active then
					s.value = math.max(0, s.value - DRAIN * TICK)
					s.lastSprint = now
					if s.value == 0 then
						s.exhausted = true
					end
				elseif now - s.lastSprint >= REGEN_DELAY then
					s.value = math.min(STAMINA_MAX, s.value + REGEN * TICK)
					if s.exhausted and s.value >= RECOVER then
						s.exhausted = false
					end
				end
				local speed = stunned and 0 or blocking and 7 or aiming and 8 or active and SPRINT_SPEED or WALK_SPEED
				if humanoid.WalkSpeed ~= speed then
					humanoid.WalkSpeed = speed
				end
				if player:GetAttribute("SprintActif") ~= active then
					player:SetAttribute("SprintActif", active)
				end
				local shown = math.floor(s.value + 0.5)
				if player:GetAttribute("Endurance") ~= shown then
					player:SetAttribute("Endurance", shown)
				end
			end
		end
	end
end)

local function onPlayer(player)
	stamina[player] = { value = STAMINA_MAX, exhausted = false, lastSprint = 0 }
	player:SetAttribute("Endurance", STAMINA_MAX)
	player.CharacterAdded:Connect(function()
		player:SetAttribute("Sprinting", false)
		stamina[player] = { value = STAMINA_MAX, exhausted = false, lastSprint = 0 }
	end)
end
Players.PlayerAdded:Connect(onPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayer(player)
end
