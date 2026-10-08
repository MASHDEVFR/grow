-- Boucliers des camps avec l'effet DistanceFade (module de xander22, ReplicatedStorage.DistanceFade),
-- d'après les vidéos choisies par l'utilisateur :
-- bouclier ADVERSE = « barrière rouge » (lueur rouge qui monte en approchant : interdit, on y perd de la vie) ;
-- bouclier de SON camp = hexagones de sa couleur qui apparaissent puis s'élargissent et s'effacent en passant (ouverture).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local DistanceFade = require(ReplicatedStorage:WaitForChild("DistanceFade"))

local player = Players.LocalPlayer
local shields = workspace:WaitForChild("Map"):WaitForChild("Boucliers")
local OWN_SHIELD = { Rouges = "CampRouge", Bleus = "CampBleu" }
local TEAM_COLORS = { Rouges = Color3.fromRGB(255, 80, 80), Bleus = Color3.fromRGB(90, 190, 255) }
local HEX_TEXTURE = "rbxassetid://74713131719476" -- hexagones blancs sur fond transparent (references/textures/hex.py)
local HEX_SIZE = Vector2.new(8, 8 * 591 / 512) -- l'image fait 512 × 591 pixels

-- Barrière rouge : fond rouge sans texture, de plus en plus fort en approchant
local enemyFade = DistanceFade.new()
enemyFade:UpdateSettings({
	DistanceOuter = 30, DistanceInner = 4, EffectRadius = 24, EffectRadiusMin = 6,
	TextureTransparency = 1, TextureTransparencyMin = 1,
	BackgroundColor = Color3.fromRGB(255, 40, 70), BackgroundTransparency = 0.45, BackgroundTransparencyMin = 1,
	Brightness = 2,
})

-- Ses hexagones : visibles un peu avant, puis s'agrandissent en s'effaçant (ouverture)
local ownFade = DistanceFade.new()
ownFade:UpdateSettings({
	DistanceOuter = 25, DistanceInner = 3, EffectRadius = 26, EffectRadiusMin = 8,
	Texture = HEX_TEXTURE, TextureSize = HEX_SIZE,
	TextureTransparency = 1, TextureTransparencyMin = 0, Brightness = 3,
})

-- L'équipe est choisie à l'arrivée et ne change plus ensuite
while not (player.Team and OWN_SHIELD[player.Team.Name]) do
	player:GetPropertyChangedSignal("Team"):Wait()
end
ownFade:UpdateSettings({ TextureColor = TEAM_COLORS[player.Team.Name] })
local own = OWN_SHIELD[player.Team.Name]
shields:WaitForChild("CampRouge")
shields:WaitForChild("CampBleu")
for _, shield in ipairs(shields:GetChildren()) do
	local fade = shield.Name == own and ownFade or enemyFade
	fade:AddFace(shield, Enum.NormalId.Front)
	fade:AddFace(shield, Enum.NormalId.Back)
end

RunService.Heartbeat:Connect(function()
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root then
		enemyFade:Step(root.Position)
		ownFade:Step(root.Position)
	end
end)
