-- Ambiance sonore de la zone de combat (idée du tutoriel « Sound Ambience System ») : forêt de nuit en boucle.
-- Dégradé : on commence à l'entendre RAMP studs avant la zone, et le volume monte en approchant.
-- Le son du tutoriel (5356133579) est privé : remplacé par un son public de ProSoundEffects.
local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")

local AMBIENCE_ID = "rbxassetid://9112799929" -- Jungle Ambience 1 (nuit, insectes, grillons), boucle de 36 s
local VOLUME = 0.4 -- volume dans la zone
local RAMP = 80 -- distance (studs) avant la zone où le son commence
local COMBAT_HALF_Z = 400 -- zone de combat : z entre -400 et 400 (même limite que TeamService)
local SMOOTH = 0.3 -- douceur des changements de volume (0..1, plus petit = plus doux)

local player = Players.LocalPlayer
local sound = Instance.new("Sound")
sound.Name = "AmbianceZoneCombat"
sound.SoundId = AMBIENCE_ID
sound.Looped = true
sound.Volume = 0
sound.Parent = SoundService

while true do
	task.wait(0.1)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	local target = 0
	if root then
		local outside = math.max(0, math.abs(root.Position.Z) - COMBAT_HALF_Z) -- 0 dans la zone
		target = VOLUME * (1 - math.clamp(outside / RAMP, 0, 1))
	end
	sound.Volume += (target - sound.Volume) * SMOOTH
	if target > 0 and not sound.IsPlaying then
		sound:Play()
	end
end
