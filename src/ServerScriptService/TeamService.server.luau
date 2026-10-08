-- Choix du camp : le joueur choisit Rouges ou Bleus, reçoit une base libre (au hasard) et apparaît devant.
-- Le serveur vérifie tout (camp valide, pas déjà choisi, place libre). Players.CharacterAutoLoads = false :
-- le personnage n'apparaît qu'après le choix, puis réapparaît devant sa base après chaque mort.
-- Le client (TeamSelect) compte les joueurs avec Team:GetPlayers() et lit le nombre de places dans l'attribut
-- "Max" de chaque Team (les bases lointaines n'arrivent pas chez le client à cause du StreamingEnabled).
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local TEAMS = { Rouge = Teams.Rouges, Bleu = Teams.Bleus }
local bases = workspace:WaitForChild("Map"):WaitForChild("Bases")

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage
-- ChooseTeam (client -> serveur) : argument "Rouge" ou "Bleu" ; renvoie ok, message d'erreur
local choose = Instance.new("RemoteFunction")
choose.Name = "ChooseTeam"
choose.Parent = remotes

for teamId, team in pairs(TEAMS) do
	local n = 0
	for _, base in ipairs(bases:GetChildren()) do
		if base:GetAttribute("Team") == teamId then
			n += 1
		end
	end
	team:SetAttribute("Max", n)
end

local function setLabel(base, text)
	local bb = base:FindFirstChildOfClass("BillboardGui")
	if bb then
		bb.TextLabel.Text = text
	end
end

local function defaultLabel(base)
	return ("Base %s %d"):format(base:GetAttribute("Team"):lower(), base:GetAttribute("Slot"))
end

choose.OnServerInvoke = function(player, teamId)
	if typeof(teamId) ~= "string" or not TEAMS[teamId] then
		return false, "Camp inconnu"
	end
	if player:GetAttribute("BaseName") then
		return false, "Camp déjà choisi"
	end
	local free = {}
	for _, base in ipairs(bases:GetChildren()) do
		if base:GetAttribute("Team") == teamId and not base:GetAttribute("OwnerId") then
			table.insert(free, base)
		end
	end
	if #free == 0 then
		return false, "Ce camp est complet"
	end
	-- pas d'attente entre la recherche et la réservation : deux joueurs ne peuvent pas prendre la même base
	local base = free[math.random(#free)]
	base:SetAttribute("OwnerId", player.UserId)
	player:SetAttribute("BaseName", base.Name)
	setLabel(base, "Base de " .. player.DisplayName)
	player.Team = TEAMS[teamId]
	player.RespawnLocation = base.Apparition
	player:LoadCharacter()
	return true
end

-- Camp protégé : les joueurs traversent les boucliers (groupes "Rouges"/"Bleus"), les créatures (Default) non.
-- Un joueur dans le camp ADVERSE perd ENEMY_CAMP_DPS points de vie par seconde (assez pour forcer le demi-tour)
-- et reçoit l'attribut "CampEnnemi" (message d'alerte affiché par CampWarning).
local ENEMY_CAMP_DPS = 25
local CAMP_BORDER_Z = 400 -- camp rouge : z > 400 ; camp bleu : z < -400 (Map.Boucliers)
local TICK = 0.25

local function enemyCampOf(teamName, position)
	if teamName == "Bleus" then
		return position.Z > CAMP_BORDER_Z
	elseif teamName == "Rouges" then
		return position.Z < -CAMP_BORDER_Z
	end
	return false
end

task.spawn(function()
	while true do
		task.wait(TICK)
		for _, player in ipairs(Players:GetPlayers()) do
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local inside = player.Team ~= nil and root ~= nil and humanoid ~= nil and humanoid.Health > 0
				and enemyCampOf(player.Team.Name, root.Position)
			if inside then
				humanoid:TakeDamage(ENEMY_CAMP_DPS * TICK)
			end
			if player:GetAttribute("CampEnnemi") ~= inside then
				player:SetAttribute("CampEnnemi", inside)
			end
		end
	end
end)

-- Les pièces du personnage prennent le groupe de collision de son équipe
local function setCollisionGroup(character, group)
	for _, p in ipairs(character:GetDescendants()) do
		if p:IsA("BasePart") then
			p.CollisionGroup = group
		end
	end
	character.DescendantAdded:Connect(function(p)
		if p:IsA("BasePart") then
			p.CollisionGroup = group
		end
	end)
end

local function onPlayer(player)
	player.CharacterAdded:Connect(function(character)
		if player.Team then
			setCollisionGroup(character, player.Team.Name)
		end
		character:WaitForChild("Humanoid").Died:Connect(function()
			task.wait(Players.RespawnTime)
			if player.Parent then
				player:LoadCharacter()
			end
		end)
	end)
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayer(player)
end

Players.PlayerRemoving:Connect(function(player)
	local base = bases:FindFirstChild(player:GetAttribute("BaseName") or "")
	if base then
		base:SetAttribute("OwnerId", nil)
		setLabel(base, defaultLabel(base))
	end
end)
