-- Alerte quand on est dans le camp adverse (attribut "CampEnnemi" posé par TeamService, qui inflige les dégâts).
local player = game:GetService("Players").LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "AlerteCamp"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local label = Instance.new("TextLabel")
label.AnchorPoint = Vector2.new(0.5, 0)
label.Position = UDim2.fromScale(0.5, 0.15)
label.Size = UDim2.fromScale(0.7, 0.07)
label.BackgroundTransparency = 1
label.Font = Enum.Font.FredokaOne
label.TextScaled = true
label.TextColor3 = Color3.fromRGB(255, 70, 60)
label.TextStrokeTransparency = 0.2
label.Text = "⚠ CAMP ENNEMI — FAIS DEMI-TOUR !"
label.Visible = false
label.Parent = gui

local function refresh()
	label.Visible = player:GetAttribute("CampEnnemi") == true
end
player:GetAttributeChangedSignal("CampEnnemi"):Connect(refresh)
refresh()
