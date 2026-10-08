-- Outils de combat partagés par les scripts serveur.
-- Cibles = ennemis PNJ + Servants des autres joueurs (PvP), jamais dans la zone sûre.
-- Statuts (attributs sur le modèle) : StunUntil, SlowUntil, IFrameUntil, CounterUntil (os.clock serveur), Blocking, BlockStart,
-- Posture (0–100) + PostureT. Geste affiché : Act + ActT (heure serveur), lus par StarterPlayerScripts.WeaponAnimations.
-- Règles façon VV: Ultimatum : bloquer remplit la posture (pleine = garde brisée), déviation verte (parfaite) ou orange,
-- attaques rouges (seules la déviation parfaite et le contre marchent), attaques de zone (seule l'esquive marche).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Combat = {}

local BLOCK_TAKEN = 0.2 -- en bloquant, on ne prend que 20 % des dégâts
local PERFECT_WINDOW = 0.15 -- garde levée moins de 0,15 s avant le coup = déviation parfaite (verte)
local DEFLECT_WINDOW = 0.3 -- moins de 0,3 s = déviation correcte (orange)
local GUARD_BREAK_STUN = 1.3
local POSTURE_MAX = 100
local GREEN, ORANGE, RED = Color3.fromRGB(110, 255, 140), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 80, 80)

-- Grow: the two camps lie beyond the combat strip.

function Combat.inSafeZone(position)
	return math.abs(position.Z) > 400
end

-- Pièce lumineuse temporaire qui grossit et s'efface
function Combat.fx(cframe, size, color, shape, duration, endSize)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	p.Shape = shape or Enum.PartType.Block
	p.Color = color
	p.Size = size
	p.CFrame = cframe
	p.Transparency = 0.2
	p.Parent = workspace
	TweenService:Create(p, TweenInfo.new(duration), { Transparency = 1, Size = endSize or size }):Play()
	Debris:AddItem(p, duration + 0.05)
	return p
end

-- Chiffre (ou mot) qui monte et s'efface au-dessus d'une cible
function Combat.showDamage(position, amount, color)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = position + Vector3.new(math.random(-10, 10) / 10, 2.5, math.random(-10, 10) / 10)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(110, 36)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 90
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = if typeof(amount) == "number" then tostring(math.floor(amount + 0.5)) else amount
	label.Parent = gui
	anchor.Parent = workspace
	TweenService:Create(anchor, TweenInfo.new(0.8), { Position = anchor.Position + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(0.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(anchor, 0.9)
end

-- Joue un son rangé dans le modèle par ViralWorker (ex. "Swing" dans l'arme, "Impact"/"Death" dans la tête).
-- On joue une copie pour que les coups rapides se superposent au lieu de se couper.
function Combat.playSound(model, name)
	local sound = model:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		local copy = sound:Clone()
		copy.Parent = sound.Parent
		copy:Play()
		Debris:AddItem(copy, (if copy.TimeLength > 0 then copy.TimeLength else 3) + 0.1)
	end
end

local function flash(model, color)
	local h = Instance.new("Highlight")
	h.FillColor = color or Color3.new(1, 1, 1)
	h.FillTransparency = 0.4
	h.OutlineTransparency = 1
	h.Parent = model
	Debris:AddItem(h, 0.12)
end

function Combat.isStunned(model)
	return (model:GetAttribute("StunUntil") or 0) > os.clock()
end

function Combat.stun(model, duration)
	model:SetAttribute("StunUntil", math.max(model:GetAttribute("StunUntil") or 0, os.clock() + duration))
	-- Même fin, en heure serveur partagée : le client la lit pour ne pas prédire un geste interdit
	model:SetAttribute("StunEndT", math.max(model:GetAttribute("StunEndT") or 0, workspace:GetServerTimeNow() + duration))
end

function Combat.slow(model, duration)
	model:SetAttribute("SlowUntil", os.clock() + duration)
end

-- Geste à afficher (lu par WeaponAnimations sur tous les clients)
function Combat.setAct(model, name)
	model:SetAttribute("Act", name)
	model:SetAttribute("ActT", workspace:GetServerTimeNow())
end

-- Garde levée (contour bleu visible par tous) ou baissée
function Combat.setBlocking(model, on)
	model:SetAttribute("Blocking", on)
	local guard = model:FindFirstChild("Garde")
	if on then
		model:SetAttribute("BlockStart", os.clock())
		if not guard then
			guard = Instance.new("Highlight")
			guard.Name = "Garde"
			guard.FillColor = Color3.fromRGB(120, 170, 255)
			guard.FillTransparency = 0.75
			guard.OutlineColor = Color3.fromRGB(190, 215, 255)
			guard.Parent = model
		end
	elseif guard then
		guard:Destroy()
	end
end

-- Projette la cible. Pour le Servant d'un joueur, le serveur prend la main sur sa physique un instant.
function Combat.knockback(target, velocity)
	local root = target:FindFirstChild("HumanoidRootPart")
	local hum = target:FindFirstChildOfClass("Humanoid")
	if not root or not hum or root.Anchored then
		return -- personnage immobilisé pendant sa cinématique
	end
	local owner = Players:GetPlayerFromCharacter(target)
	if owner then
		root:SetNetworkOwner(nil)
	end
	hum.PlatformStand = true -- perd l'équilibre, sinon le Humanoid annule la poussée
	root.AssemblyLinearVelocity = velocity
	task.delay(0.6, function()
		if hum.Parent then
			hum.PlatformStand = false
		end
		if owner and root:IsDescendantOf(workspace) and owner.Parent then
			root:SetNetworkOwner(owner)
		end
	end)
end

function Combat.guardBreak(model)
	model:SetAttribute("Posture", 0)
	Combat.setBlocking(model, false)
	Combat.stun(model, GUARD_BREAK_STUN)
	Combat.setAct(model, "GardeBrisee")
	local pos = model:GetPivot().Position
	Combat.showDamage(pos, "GARDE BRISÉE", Color3.fromRGB(255, 210, 90))
	Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), Color3.fromRGB(255, 220, 130), Enum.PartType.Ball, 0.35, Vector3.new(10, 10, 10))
end

-- Remplit la barre de posture ; pleine = garde brisée. Retourne true si elle vient de casser.
function Combat.addPosture(model, amount)
	local p = (model:GetAttribute("Posture") or 0) + amount
	model:SetAttribute("PostureT", os.clock())
	if p >= POSTURE_MAX then
		Combat.guardBreak(model)
		return true
	end
	model:SetAttribute("Posture", p)
	return false
end

-- La posture redescend seule après 1,5 s sans coup et sans garde levée
function Combat.recoverPosture(model, dt)
	local p = model:GetAttribute("Posture") or 0
	if p > 0 and not model:GetAttribute("Blocking") and os.clock() - (model:GetAttribute("PostureT") or 0) > 1.5 then
		model:SetAttribute("Posture", math.max(0, p - 18 * dt))
	end
end

local function isPlayerInSafeZone(model)
	return Players:GetPlayerFromCharacter(model) ~= nil and Combat.inSafeZone(model:GetPivot().Position)
end

-- Inflige des dégâts. attacker = modèle de l'attaquant (Servant d'un joueur ou ennemi PNJ).
-- opts : stun (secondes), knockback (Vector3), posture (dégâts de posture), unblockable (ni blocage ni déviation),
-- red (attaque rouge : seules la déviation parfaite et le contre marchent), aoe (attaque de zone : seule l'esquive marche)
-- Retourne "hit", "blocked", "parried", "countered", "dodged" ou nil (rien ne s'est passé)
function Combat.damageTarget(target, amount, attacker, opts)
	opts = opts or {}
	local hum = target:FindFirstChildOfClass("Humanoid")
	if target == attacker or not hum or hum.Health <= 0 or isPlayerInSafeZone(target) then
		return nil
	end
	if target:GetAttribute("NPActive") then
		-- Figé pendant sa cinématique de Noble Phantasm : intouchable (il ne peut ni bloquer ni esquiver)
		Combat.showDamage(target:GetPivot().Position, "INVULNÉRABLE", Color3.fromRGB(255, 215, 120))
		return nil
	end
	local attackerPlayer = Players:GetPlayerFromCharacter(attacker)
	local victimPlayer = Players:GetPlayerFromCharacter(target)
	if attackerPlayer and victimPlayer and isPlayerInSafeZone(attacker) then
		return nil -- pas de PvP depuis la zone sûre
	end
	local pos = target:GetPivot().Position
	local now = os.clock()
	if attackerPlayer and victimPlayer and attackerPlayer.Team == victimPlayer.Team then return nil end

	-- Esquive : invincible pendant le bond
	if (target:GetAttribute("IFrameUntil") or 0) > now then
		Combat.showDamage(pos, "ESQUIVE", Color3.fromRGB(200, 230, 255))
		return "dodged"
	end

	-- Contre (F) : répond à tout sauf aux attaques de zone, et riposte aussitôt
	if (target:GetAttribute("CounterUntil") or 0) > now and not opts.aoe then
		target:SetAttribute("CounterUntil", 0)
		target:SetAttribute("Countered", true)
		Combat.setAct(target, "ContreFrappe")
		Combat.stun(attacker, 1)
		Combat.setAct(attacker, "Touche")
		flash(attacker, RED)
		Combat.showDamage(pos, "CONTRE !", RED)
		Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), RED, Enum.PartType.Ball, 0.3, Vector3.new(11, 11, 11))
		Combat.addPosture(attacker, 45)
		Combat.damageTarget(attacker, target:GetAttribute("CounterDamage") or 30, target, { unblockable = true, posture = 0 })
		return "countered"
	end

	local guardBroken = false
	if target:GetAttribute("Blocking") and not opts.unblockable and not opts.aoe then
		local since = now - (target:GetAttribute("BlockStart") or 0)
		if since <= PERFECT_WINDOW then
			-- Déviation parfaite (verte) : rien ne passe, l'attaquant chancelle et perd de la posture
			Combat.stun(attacker, 0.8)
			Combat.setAct(attacker, "Touche")
			Combat.addPosture(attacker, 30)
			Combat.setAct(target, "Deviation")
			flash(attacker, GREEN)
			Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), GREEN, Enum.PartType.Ball, 0.3, Vector3.new(9, 9, 9))
			Combat.showDamage(pos, "DÉVIATION PARFAITE", GREEN)
			return "parried"
		elseif since <= DEFLECT_WINDOW and not opts.red then
			-- Déviation correcte (orange) : rien ne passe, petit déséquilibre
			Combat.stun(attacker, 0.35)
			Combat.addPosture(attacker, 12)
			Combat.addPosture(target, 8)
			Combat.setAct(target, "Deviation")
			Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), ORANGE, Enum.PartType.Ball, 0.25, Vector3.new(7, 7, 7))
			Combat.showDamage(pos, "DÉVIATION", ORANGE)
			return "parried"
		elseif not opts.red then
			-- Blocage : 20 % des dégâts, la posture se remplit
			local blockedDamage = amount * BLOCK_TAKEN
			hum:TakeDamage(blockedDamage)
			Combat.showDamage(pos, amount * BLOCK_TAKEN, Color3.fromRGB(170, 170, 190))
			if not Combat.addPosture(target, opts.posture or amount * 0.8) then
				return "blocked"
			end
			amount -= blockedDamage
			guardBroken = true -- ne pas compter deux fois les dégâts déjà absorbés
		else
			Combat.guardBreak(target) -- une attaque rouge ne se bloque pas
			guardBroken = true
		end
	end

	hum:TakeDamage(amount)
	if attackerPlayer then
		target:SetAttribute("LastHitBy", attackerPlayer.UserId)
	end
	flash(target)
	Combat.playSound(target, "Impact")
	Combat.showDamage(pos, amount, if victimPlayer then Color3.fromRGB(255, 80, 80) else Color3.fromRGB(255, 230, 120))
	if opts.stun then
		Combat.stun(target, opts.stun)
	end
	if not guardBroken and not Combat.addPosture(target, opts.posture or 6) then
		Combat.setAct(target, if opts.knockback then "Projete" else "Touche")
	end
	if opts.knockback then
		Combat.knockback(target, opts.knockback)
	end
	return "hit"
end

-- Toutes les cibles vivantes pour cet attaquant : ennemis PNJ + Servants des autres joueurs hors zone sûre
function Combat.livingTargets(attacker)
	local list = {}
	for _, e in CollectionService:GetTagged("Enemy") do
		local hum = e:FindFirstChildOfClass("Humanoid")
		if e ~= attacker and hum and hum.Health > 0 then
			table.insert(list, e)
		end
	end
	for _, player in Players:GetPlayers() do
		local c = player.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if c and c ~= attacker and c.Parent and hum and hum.Health > 0 and not Combat.inSafeZone(c:GetPivot().Position) then
			table.insert(list, c)
		end
	end
	return list
end

-- Cibles devant `origin` dans la direction `dir` (aplatie), de la plus proche à la plus loin.
-- minDot : 1 = droit devant seulement, 0 = demi-cercle, -2 = tout autour
function Combat.targetsInCone(attacker, origin, dir, range, minDot)
	local hits = {}
	for _, t in Combat.livingTargets(attacker) do
		local offset = t:GetPivot().Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local dist = flat.Magnitude
		if dist <= range and (dist < 3 or flat.Unit:Dot(dir) >= minDot) then
			table.insert(hits, { target = t, dist = dist })
		end
	end
	table.sort(hits, function(a, b)
		return a.dist < b.dist
	end)
	local out = {}
	for _, h in hits do
		table.insert(out, h.target)
	end
	return out
end

function Combat.targetsInRadius(attacker, center, radius)
	return Combat.targetsInCone(attacker, center, Vector3.xAxis, radius, -2)
end

-- Cibles dans un rectangle qui part de `origin` vers `dir`
function Combat.targetsInLine(attacker, origin, dir, length, halfWidth)
	local out = {}
	for _, t in Combat.livingTargets(attacker) do
		local offset = t:GetPivot().Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local along = flat:Dot(dir)
		if along >= -1 and along <= length and (flat - dir * along).Magnitude <= halfWidth then
			table.insert(out, t)
		end
	end
	return out
end

-- La posture redescend pour tout le monde (joueurs, même sans arme en main, et PNJ) :
-- une seule boucle ici plutôt qu'une par arme.
task.spawn(function()
	while true do
		local dt = task.wait(0.1)
		for _, player in Players:GetPlayers() do
			if player.Character then
				Combat.recoverPosture(player.Character, dt)
			end
		end
		for _, enemy in CollectionService:GetTagged("Enemy") do
			Combat.recoverPosture(enemy, dt)
		end
	end
end)

return Combat

