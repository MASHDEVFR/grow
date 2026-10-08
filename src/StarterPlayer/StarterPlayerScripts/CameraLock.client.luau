-- Verrouillage de caméra (comme le « shift lock », mais sur Alt et pour tous les joueurs, sans réglage Roblox) :
-- souris au centre, vue par-dessus l'épaule, le personnage regarde où vise la caméra.
-- Alt : verrouille / déverrouille. Repris du jeu Graal (D:\ROBLOX_COMMUN\code_graal\CameraLock.luau).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local SHOULDER_OFFSET = Vector3.new(1.75, 0.6, 0)
local TOGGLE_KEYS = { [Enum.KeyCode.LeftAlt] = true, [Enum.KeyCode.RightAlt] = true }

local locked = false
local wasActive = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and TOGGLE_KEYS[input.KeyCode] then
		locked = not locked
	end
end)

RunService:BindToRenderStep("CameraLock", Enum.RenderPriority.Camera.Value + 1, function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local active = locked and humanoid and root and humanoid.Health > 0 and not humanoid.PlatformStand

	if not active then
		-- On ne rend la main qu'une fois, au déverrouillage : sinon on écraserait chaque image
		-- l'AutoRotate coupé par d'autres scripts (visée à l'arc) et le personnage tremblerait.
		if wasActive then
			wasActive = false
			if humanoid then
				humanoid.AutoRotate = true
				humanoid.CameraOffset = Vector3.zero
			end
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end
		return
	end

	wasActive = true
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	humanoid.AutoRotate = false
	humanoid.CameraOffset = SHOULDER_OFFSET
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
end)
