-- UI components -------------------------------------------------------------
local UI = {}
do
	local TweenService = game:GetService("TweenService")

	UI.Colors = {
		gold = Color3.fromRGB(255, 196, 40),
		orange = Color3.fromRGB(255, 142, 36),
		red = Color3.fromRGB(236, 64, 64),
		pink = Color3.fromRGB(240, 96, 196),
		purple = Color3.fromRGB(162, 96, 255),
		blue = Color3.fromRGB(60, 150, 255),
		cyan = Color3.fromRGB(56, 214, 230),
		green = Color3.fromRGB(86, 200, 60),
		grey = Color3.fromRGB(150, 158, 172),
		slate = Color3.fromRGB(52, 60, 86),
		dark = Color3.fromRGB(28, 30, 40),
		blood = Color3.fromRGB(176, 28, 36),
		white = Color3.fromRGB(255, 255, 255),
		black = Color3.fromRGB(0, 0, 0),
	}

	UI.Themes = {
		-- Dark and gritty: horror, survival, war.
		dark = {
			font = Enum.Font.GothamBlack,
			titleFont = Enum.Font.GothamBlack,
			text = Color3.fromRGB(242, 232, 226),
			outline = Color3.fromRGB(8, 5, 6),
			outlineThickness = 2,
			textOutline = 2,
			lip = 3,
			lipShade = 0.6,
			shine = 0.14,
			corner = 4,
			patternTile = 64,
			patternTransparency = 0.85,
			accent = UI.Colors.blood,
			panel = Color3.fromRGB(22, 17, 19),
			glass = false,
		},
	}

	local theme = UI.Themes.dark

	-- The look of everything built after it: a theme name, and overrides such as { accent = UI.Colors.gold }.
	function UI.setTheme(name, overrides)
		local base = if type(name) == "table" then name else UI.Themes[name]
		assert(base, "UI.setTheme: unknown theme " .. tostring(name))
		local merged = table.clone(base)
		for key, value in pairs(overrides or {}) do
			if key == "colors" and type(value) == "table" then
				-- The game's own colours behind the names the components use:
				-- a buy button's green, a close button's red, a currency's gold.
				for colorName, color in pairs(value) do
					UI.Colors[colorName] = color
				end
			else
				merged[key] = value
			end
		end
		theme = merged
		return theme
	end

	function UI.shade(color, amount)
		return color:Lerp(Color3.new(0, 0, 0), amount)
	end

	function UI.tint(color, amount)
		return color:Lerp(Color3.new(1, 1, 1), amount)
	end

	local function corner(parent, radius)
		if not radius or radius <= 0 then
			return
		end
		local round = Instance.new("UICorner")
		round.CornerRadius = UDim.new(0, radius)
		round.Parent = parent
	end

	local function outline(parent, color, thickness, aroundText)
		if not thickness or thickness <= 0 then
			return nil
		end
		local stroke = Instance.new("UIStroke")
		stroke.Color = color
		stroke.Thickness = thickness
		stroke.LineJoinMode = Enum.LineJoinMode.Round
		stroke.ApplyStrokeMode = if aroundText then Enum.ApplyStrokeMode.Contextual else Enum.ApplyStrokeMode.Border
		stroke.Parent = parent
		return stroke
	end

	-- How bright a colour reads (0 dark, 1 light), and how far apart two are.
	local function luminance(color)
		local function channel(v)
			return if v <= 0.03928 then v / 12.92 else ((v + 0.055) / 1.055) ^ 2.4
		end
		return 0.2126 * channel(color.R) + 0.7152 * channel(color.G) + 0.0722 * channel(color.B)
	end
	local function contrast(a, b)
		local la, lb = luminance(a), luminance(b)
		return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
	end
	-- Text that reads on a face of that colour: the theme's text colour when it stands out, else white or the outline's dark, whichever stands out more.
	function UI.readable(background, preferred)
		local text = preferred or theme.text
		if contrast(text, background) >= 3 then
			return text
		end
		local dark = if luminance(theme.outline) < 0.2 then theme.outline else Color3.new(0.06, 0.06, 0.08)
		local light = Color3.new(1, 1, 1)
		return if contrast(light, background) >= contrast(dark, background) then light else dark
	end

	local function gradient(parent, top, bottom)
		local fade = Instance.new("UIGradient")
		fade.Rotation = 90
		fade.Color = ColorSequence.new(top, bottom)
		fade.Parent = parent
		return fade
	end

	local function place(object, props)
		if props.name then
			object.Name = props.name
		end
		if props.size then
			object.Size = props.size
		end
		if props.position then
			object.Position = props.position
		end
		if props.anchor then
			object.AnchorPoint = props.anchor
		end
		if props.zIndex then
			object.ZIndex = props.zIndex
		end
		if props.layoutOrder then
			object.LayoutOrder = props.layoutOrder
		end
		if props.visible ~= nil then
			object.Visible = props.visible
		end
	end

	-- The layered base of every piece: a darker lip under a gradient face, an outline, an optional texture.
	function UI.surface(parent, props)
		props = props or {}
		local color = props.color or theme.accent
		local base = if props.button then Instance.new("TextButton") else Instance.new("Frame")
		if props.button then
			base.Text = ""
			base.AutoButtonColor = false
		end
		base.Name = "Surface"
		base.BorderSizePixel = 0
		base.Size = UDim2.fromOffset(240, 72)
		base.ZIndex = 2
		place(base, props)

		local radius = if props.corner ~= nil then props.corner else theme.corner
		local lip = if props.lip ~= nil then props.lip else theme.lip

		if theme.glass then
			base.BackgroundColor3 = UI.shade(color, 0.82)
			base.BackgroundTransparency = props.transparency or 0.12
		else
			base.BackgroundColor3 = UI.shade(color, theme.lipShade)
			base.BackgroundTransparency = props.transparency or 0
		end
		corner(base, radius)
		outline(base, if theme.glass then color else theme.outline, props.outline or theme.outlineThickness)

		local face = Instance.new("Frame")
		face.Name = "Face"
		face.BorderSizePixel = 0
		face.BackgroundColor3 = Color3.new(1, 1, 1)
		face.BackgroundTransparency = if theme.glass then 0.72 else (props.transparency or 0)
		face.Size = UDim2.new(1, 0, 1, -lip)
		face.ZIndex = base.ZIndex
		corner(face, radius)
		gradient(face, UI.tint(color, theme.shine), color)

		local texture = if props.pattern ~= nil then props.pattern else theme.pattern
		if texture then
			local tile = Instance.new("ImageLabel")
			tile.Name = "Texture"
			tile.BackgroundTransparency = 1
			tile.Image = texture
			tile.ImageTransparency = theme.patternTransparency
			tile.ScaleType = Enum.ScaleType.Tile
			tile.TileSize = UDim2.fromOffset(theme.patternTile, theme.patternTile)
			tile.Size = UDim2.fromScale(1, 1)
			tile.ZIndex = face.ZIndex
			corner(tile, radius)
			tile.Parent = face
		end
		face.Parent = base

		local content = Instance.new("Frame")
		content.Name = "Content"
		content.BackgroundTransparency = 1
		content.Size = UDim2.new(1, 0, 1, -lip)
		content.ZIndex = base.ZIndex + 1
		content.Parent = base

		base.Parent = parent
		return base, content
	end

	-- Outlined text that fits its box.
	function UI.label(parent, props)
		props = props or {}
		local label = Instance.new("TextLabel")
		label.Name = "Label"
		label.BackgroundTransparency = 1
		label.Size = UDim2.fromScale(1, 1)
		label.Font = props.font or (if props.title then theme.titleFont else theme.font)
		label.Text = props.text or ""
		label.TextColor3 = props.color or theme.text
		label.TextScaled = true
		label.RichText = props.rich == true
		label.TextXAlignment = props.align or Enum.TextXAlignment.Center
		label.TextYAlignment = Enum.TextYAlignment.Center
		place(label, props)

		local limit = Instance.new("UITextSizeConstraint")
		limit.MaxTextSize = props.maxSize or 64
		limit.MinTextSize = 6
		limit.Parent = label

		local thickness = if props.outline ~= nil then props.outline else theme.textOutline
		-- A stroke the colour of the text swallows its letters (24/09: brown text,
		-- brown outline, every label of a HUD a blob nobody could read). Dark text
		-- needs no outline, light text takes a dark one — and never a stroke
		-- thicker than the letters can carry: it follows the rendered size.
		local strokeColor = theme.outline
		if thickness > 0 and contrast(label.TextColor3, strokeColor) < 2 then
			if luminance(label.TextColor3) < 0.4 then
				thickness = 0
			else
				strokeColor = Color3.new(0, 0, 0)
			end
		end
		local stroke = outline(label, strokeColor, thickness, true)
		if props.gradient then
			gradient(label, props.gradient[1], props.gradient[2])
		end
		label.Parent = parent
		if stroke then
			local function fit()
				stroke.Thickness = math.clamp(math.floor(label.TextBounds.Y / 11 + 0.5), 1, thickness)
			end
			fit()
			label:GetPropertyChangedSignal("TextBounds"):Connect(fit)
		end
		return label
	end

	-- What a button runs when it is clicked, connected and also registered under
	-- the button, so a playtest's press(path) can run the very same function once
	-- it has checked that a click would land on the button. Held strongly and
	-- dropped when the button is destroyed: with weak keys, Roblox collected the
	-- entries in play while the buttons were still on screen, and every real
	-- button came back "unpressable".
	-- A script written before that still makes the weak table: replaced here.
	if type(shared.uiHandlers) ~= "table" or getmetatable(shared.uiHandlers) ~= nil then
		shared.uiHandlers = {}
	end
	-- A button given a second handler runs both when pressed, as a click does.
	local function activate(button, handler)
		local handlers = shared.uiHandlers
		local before = handlers[button]
		handlers[button] = if before
			then function(...)
				task.spawn(before, ...)
				handler(...)
			end
			else handler
		local connection = button.Activated:Connect(handler)
		button.Destroying:Connect(function()
			handlers[button] = nil
		end)
		return connection
	end

	-- What a button already in the interface runs when it is clicked — one built
	-- with build_ui, or any TextButton or ImageButton: connected like
	-- button.Activated:Connect(handler), and registered so a playtest's
	-- press(path) runs it too. A click connected by hand cannot be run from a
	-- playtest (02/10: 27 of a week's 190 unverified tasks ended on buttons that
	-- came back "unpressable"). Returns the connection.
	function UI.onClick(button, handler)
		return activate(button, handler)
	end

	-- A quick pulse when a value changes: coins earned, a kill, a level up.
	function UI.bump(object)
		local scale = object:FindFirstChild("BumpScale") or Instance.new("UIScale")
		scale.Name = "BumpScale"
		scale.Scale = 1.18
		scale.Parent = object
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
	end

	-- A banner that drops in from the top and leaves on its own.
	function UI.toast(root, text, props)
		props = props or {}
		local banner, content = UI.surface(root, {
			name = "Toast",
			color = props.color or theme.accent,
			size = UDim2.fromOffset(props.width or 520, 70),
			position = UDim2.new(0.5, 0, 0, -90),
			anchor = Vector2.new(0.5, 0),
			zIndex = 90,
		})
		UI.label(content, {
			text = text,
			color = props.textColor or UI.readable(props.color or theme.accent),
			size = UDim2.fromScale(0.9, 0.62),
			position = UDim2.fromScale(0.5, 0.5),
			anchor = Vector2.new(0.5, 0.5),
		})
		TweenService:Create(banner, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Position = UDim2.new(0.5, 0, 0, 96),
		}):Play()
		task.delay(props.duration or 2.2, function()
			if not banner.Parent then
				return
			end
			local leave = TweenService:Create(banner, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.new(0.5, 0, 0, -90),
			})
			leave.Completed:Once(function()
				banner:Destroy()
			end)
			leave:Play()
		end)
		return banner
	end
end
-- End of UI components ------------------------------------------------------

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

UI.setTheme("dark", {
	accent = Color3.fromRGB(240, 128, 56),
	panel = Color3.fromRGB(38, 31, 36),
	text = Color3.fromRGB(238, 232, 210),
	outline = Color3.fromRGB(12, 13, 16),
	outlineThickness = 2,
	lip = 2,
	shine = 0.25,
	corner = 12,
	font = Enum.Font.GothamMedium,
	titleFont = Enum.Font.Bangers,
	colors = {
		gold = Color3.fromRGB(244, 180, 66),
		green = Color3.fromRGB(102, 190, 116),
		red = Color3.fromRGB(210, 73, 65),
		purple = Color3.fromRGB(160, 105, 210),
		blue = Color3.fromRGB(79, 145, 211),
		slate = Color3.fromRGB(64, 70, 76),
	}
})

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local starterGui = game:GetService("StarterGui")

local function getScreen(name)
	local existing = playerGui:FindFirstChild(name)
	if existing then
		return existing
	end
	local template = starterGui:FindFirstChild(name)
	if template then
		local copy = template:Clone()
		copy.ResetOnSpawn = false
		copy.DisplayOrder = 1
		copy.Parent = playerGui
		return copy
	end
	return playerGui:WaitForChild(name, 10)
end

local screens = {
	Weapons = getScreen("MonsterForgeUI"),
	Shop = getScreen("MonsterForgeShopUI"),
	Eggs = getScreen("MonsterForgeEggsUI"),
	Dragons = getScreen("MonsterForgeDragonsUI"),
}

local categoryButtons = getScreen("CategorySideButtons")
categoryButtons.DisplayOrder = 20

local panels = {
	Weapons = "InventoryPanel",
	Shop = "ShopPanel",
	Eggs = "EggsPanel",
	Dragons = "DragonsPanel",
}

local function notify(screen, message, color)
	screen:SetAttribute("LastAction", message)
	if UI and UI.toast then
		UI.toast(screen, message, {color = color or UI.Colors.orange, duration = 1.6})
	end
end

local function bump(button)
	if UI and UI.bump then
		UI.bump(button)
		return
	end
	local baseSize = button.Size
	local larger = UDim2.new(baseSize.X.Scale, baseSize.X.Offset + 8, baseSize.Y.Scale, baseSize.Y.Offset + 4)
	local grow = TweenService:Create(button, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = larger})
	local shrink = TweenService:Create(button, TweenInfo.new(0.12, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Size = baseSize})
	grow:Play()
	grow.Completed:Once(function()
		shrink:Play()
	end)
end

local function openScreen(key)
	local target = screens[key]
	for name, screen in screens do
		screen.Enabled = (screen == target)
	end

	local panel = target:FindFirstChild(panels[key], true)
	if panel then
		local finalPosition = panel.Position
		panel.Position = UDim2.new(finalPosition.X.Scale, finalPosition.X.Offset + 28, finalPosition.Y.Scale, finalPosition.Y.Offset + 10)
		TweenService:Create(panel, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = finalPosition}):Play()
	end
	target:SetAttribute("OpenedAt", os.clock())
	target:SetAttribute("ScreenKey", key)
end

local function button(screen, name, callback)
	local object = screen:FindFirstChild(name, true)
	if object and object:IsA("GuiButton") then
		UI.onClick(object, function()
			bump(object)
			callback(object)
		end)
	end
end

for key, screen in screens do
	button(screen, "InventoryButton", function()
		openScreen("Weapons")
	end)
	button(screen, "ShopButton", function()
		openScreen("Shop")
	end)
	button(screen, "EggsButton", function()
		openScreen("Eggs")
	end)
	button(screen, "DragonsButton", function()
		openScreen("Dragons")
	end)
end

button(categoryButtons, "ShopButton", function()
	openScreen("Shop")
	categoryButtons:SetAttribute("LastCategory", "Shop")
end)
button(categoryButtons, "IndexButton", function()
	openScreen("Weapons")
	categoryButtons:SetAttribute("LastCategory", "Weapons")
end)
button(categoryButtons, "EggCategoryButton", function()
	openScreen("Eggs")
	categoryButtons:SetAttribute("LastCategory", "Eggs")
end)
button(categoryButtons, "PawCategoryButton", function()
	openScreen("Dragons")
	categoryButtons:SetAttribute("LastCategory", "Dragons")
end)

button(screens.Weapons, "Weapon2Action", function()
	notify(screens.Weapons, "Marteau du néant équipé", UI.Colors.purple)
end)
button(screens.Weapons, "Weapon3Action", function()
	notify(screens.Weapons, "Lance cristalline équipée", UI.Colors.blue)
end)
button(screens.Weapons, "Weapon4Action", function()
	notify(screens.Weapons, "Croc d’acier équipé", UI.Colors.slate)
end)

for _, name in {"FeaturedBuy", "Shop1Buy", "Shop2Buy", "Shop3Buy", "Shop4Buy"} do
	button(screens.Shop, name, function()
		notify(screens.Shop, "Achat ajouté à ton arsenal", UI.Colors.green)
	end)
end

for _, name in {"FeaturedEggOpen", "Egg1Open", "Egg2Open", "Egg3Open", "Egg4Open"} do
	button(screens.Eggs, name, function()
		notify(screens.Eggs, "Ouverture de l’œuf lancée", UI.Colors.gold)
	end)
end

for _, name in {"FeaturedDragonView", "Dragon1View", "Dragon2View", "Dragon3View", "Dragon4View"} do
	button(screens.Dragons, name, function()
		notify(screens.Dragons, "Fiche du dragon ouverte", UI.Colors.purple)
	end)
end

for _, screen in screens do
	screen.Enabled = false
end
categoryButtons.Enabled = true
categoryButtons:SetAttribute("ScreenKey", "Categories")
categoryButtons:SetAttribute("SideButtonsReady", true)
