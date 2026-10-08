-- Écran de choix du camp à l'arrivée : ROUGES ou BLEUS, avec le nombre de joueurs sous chaque bouton.
-- Le serveur (TeamService) décide ; ici on affiche et on envoie seulement le choix.
local Players = game:GetService("Players")
local Teams = game:GetService("Teams")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local choose = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("ChooseTeam")
local camera = workspace.CurrentCamera

-- Vue de la carte derrière l'écran de choix
camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.lookAt(Vector3.new(0, 650, 1100), Vector3.new(0, 0, 0))
player.CharacterAdded:Connect(function()
	camera.CameraType = Enum.CameraType.Custom
end)

local gui = Instance.new("ScreenGui")
gui.Name = "ChoixEquipe"
gui.IgnoreGuiInset = true
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local shade = Instance.new("Frame")
shade.Size = UDim2.fromScale(1, 1)
shade.BackgroundColor3 = Color3.new(0, 0, 0)
shade.BackgroundTransparency = 0.45
shade.Parent = gui

local function text(parent, props)
	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.FredokaOne
	t.TextScaled = true
	t.TextColor3 = Color3.new(1, 1, 1)
	t.TextStrokeTransparency = 0.4
	for k, v in pairs(props) do
		t[k] = v
	end
	t.Parent = parent
	return t
end

text(shade, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.12), Size = UDim2.fromScale(0.7, 0.1), Text = "Choisis ton camp" })
local status = text(shade, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0.85), Size = UDim2.fromScale(0.6, 0.05), Text = "" })

local row = Instance.new("Frame")
row.AnchorPoint = Vector2.new(0.5, 0.5)
row.Position = UDim2.fromScale(0.5, 0.52)
row.Size = UDim2.fromScale(0.8, 0.45)
row.BackgroundTransparency = 1
row.Parent = shade
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.Padding = UDim.new(0.06, 0)
layout.Parent = row

local buttons = {}
local busy = false

local function makeChoice(teamId, team, label, color, order)
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromScale(0.42, 1)
	holder.BackgroundTransparency = 1
	holder.LayoutOrder = order
	holder.Parent = row

	local button = Instance.new("TextButton")
	button.Size = UDim2.fromScale(1, 0.72)
	button.BackgroundColor3 = color
	button.Font = Enum.Font.FredokaOne
	button.TextScaled = true
	button.TextColor3 = Color3.new(1, 1, 1)
	button.Text = label
	button.Parent = holder
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0.12, 0)
	corner.Parent = button
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Color = Color3.new(1, 1, 1)
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = button
	local pad = Instance.new("UIPadding")
	pad.PaddingTop = UDim.new(0.2, 0)
	pad.PaddingBottom = UDim.new(0.2, 0)
	pad.Parent = button

	local count = text(holder, { Position = UDim2.fromScale(0, 0.78), Size = UDim2.fromScale(1, 0.18) })

	local function refresh()
		local n = #team:GetPlayers()
		local max = team:GetAttribute("Max") or 0 -- nombre de bases du camp, publié par TeamService
		local full = max > 0 and n >= max
		count.Text = ("%d / %d joueurs"):format(n, max)
		button.Text = full and "COMPLET" or label
		button.BackgroundColor3 = full and Color3.fromRGB(90, 90, 90) or color
		button.AutoButtonColor = not full
		button.Active = not full
	end
	team.PlayerAdded:Connect(refresh)
	team.PlayerRemoved:Connect(refresh)
	team:GetAttributeChangedSignal("Max"):Connect(refresh)
	refresh()

	button.Activated:Connect(function()
		if busy or not button.Active then
			return
		end
		busy = true
		status.Text = "Un instant…"
		local ok, message = choose:InvokeServer(teamId)
		if ok then
			gui:Destroy()
		else
			status.Text = message or "Impossible, réessaie"
			busy = false
		end
	end)
	buttons[teamId] = button
end

makeChoice("Rouge", Teams.Rouges, "ROUGES", Color3.fromRGB(200, 55, 55), 1)
makeChoice("Bleu", Teams.Bleus, "BLEUS", Color3.fromRGB(50, 105, 210), 2)

-- L'écran se ferme dès que le serveur a attribué une équipe, quelle que soit la façon dont elle a été choisie
player:GetPropertyChangedSignal("Team"):Connect(function()
	if player.Team and gui.Parent then
		gui:Destroy()
	end
end)

-- Manette : un bouton sélectionné d'office
if UserInputService.GamepadEnabled then
	GuiService.SelectedObject = buttons.Rouge
end
