-- Animations des Servants façon VV: Ultimatum : garde, marche, sprint, combo de 4 coups, attaque lourde, blocage,
-- déviation, contre, esquives, réactions aux coups. Poses calculées (main, lame, pieds au sol) sur le modèle Saber
-- avec ServerStorage.AtelierClaude.SolveurPoses. Lues par StarterPlayerScripts.WeaponAnimations.
local Anim = {}

local function A(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0)) end
local V = Vector3.new

Anim.JOINTS = {"Root", "Waist", "Neck", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftWrist", "RightWrist",
	"LeftHip", "RightHip", "LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle"}
Anim.UPPER = { Waist = true, Neck = true, LeftShoulder = true, RightShoulder = true, LeftElbow = true, RightElbow = true,
	LeftWrist = true, RightWrist = true }

-- Poses : { articulations, décalage du bassin (avant = Z négatif) }
local P = {}
local function pose(name, root, waist, offset, joints)
	joints.Root, joints.Waist = root, waist
	P[name] = { joints, offset }
end
pose("GARDE", A(-5), A(0, 10, 0), V(0, -0.2, 0), { RightShoulder = A(2, 0, -22), RightElbow = A(82), RightWrist = A(-98, 0, 24),
	LeftShoulder = A(-18, 20, 40), LeftElbow = A(80), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_1_ARME", A(-5), A(0, -30, 0), V(0, -0.2, 0), { RightShoulder = A(88, -20, -54), RightElbow = A(120), RightWrist = A(-90, 0, -38),
	LeftShoulder = A(-40, 10, 48), LeftElbow = A(136), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_1_FRAPPE", A(-12), A(0, 30, 0), V(0, -0.35, -0.6), { RightShoulder = A(-20, -26, -94), RightElbow = A(28), RightWrist = A(-60, 0, 32),
	LeftShoulder = A(-50, 26, 2), LeftElbow = A(80), LeftHip = A(50, 0, -4), LeftKnee = A(-8), LeftAnkle = A(-29),
	RightHip = A(10, 0, 4), RightKnee = A(-50), RightAnkle = A(50) })
pose("M1_2_ARME", A(-5), A(0, 35, 0), V(0, -0.25, 0), { RightShoulder = A(102, 40, -62), RightElbow = A(40), RightWrist = A(-88, 0, -36),
	LeftShoulder = A(-22, 2, 28), LeftElbow = A(100), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_2_FRAPPE", A(-10), A(0, -35, 0), V(0, -0.3, -0.6), { RightShoulder = A(40, -62, -40), RightElbow = A(66), RightWrist = A(-98, 0, -14),
	LeftShoulder = A(-72, -28, 60), LeftElbow = A(140), LeftHip = A(50, 0, -4), LeftKnee = A(-18), LeftAnkle = A(-21),
	RightHip = A(-8, 0, 4), RightKnee = A(-22), RightAnkle = A(40) })
pose("M1_3_ARME", A(-15), A(-5, -15, 0), V(0, -0.5, 0), { RightShoulder = A(-18, -40, -76), RightElbow = A(60), RightWrist = A(-90, 0, 32),
	LeftShoulder = A(-70, -18, 26), LeftElbow = A(140), LeftHip = A(80, 0, -4), LeftKnee = A(-62), LeftAnkle = A(-2),
	RightHip = A(30, 0, 4), RightKnee = A(-70), RightAnkle = A(50) })
pose("M1_3_FRAPPE", A(5), A(5, 10, 0), V(0, 0.1, -0.4), { RightShoulder = A(60, -26, -90), RightElbow = A(82), RightWrist = A(-102, 0, 98),
	LeftShoulder = A(-66, 34, 48), LeftElbow = A(98), LeftHip = A(10, 0, -2), LeftKnee = A(-2), LeftAnkle = A(-12),
	RightHip = A(-22, 0, 2), RightKnee = A(-8), RightAnkle = A(25) })
pose("M1_4_ARME", A(5), A(8, 0, 0), V(0, 0.1, 0), { RightShoulder = A(114, 40, -40), RightElbow = A(80), RightWrist = A(-30, 0, 70),
	LeftShoulder = A(78, 0, 80), LeftElbow = A(78), LeftHip = A(10, 0, -2), LeftKnee = A(-10), LeftAnkle = A(-4),
	RightHip = A(-20, 0, 2), RightKnee = A(2), RightAnkle = A(13) })
pose("M1_4_FRAPPE", A(-20), A(-15, 0, 0), V(0, -0.9, -1.2), { RightShoulder = A(-32, 76, -60), RightElbow = A(112), RightWrist = A(-34, 0, -96),
	LeftShoulder = A(-70, -60, 76), LeftElbow = A(108), LeftHip = A(100, 0, -4), LeftKnee = A(-44), LeftAnkle = A(-36),
	RightHip = A(10, 0, 4), RightKnee = A(-72), RightAnkle = A(50) })
pose("LOURD_ARME", A(-10), A(0, -45, 0), V(0, -0.6, 0.3), { RightShoulder = A(118, -66, -18), RightElbow = A(116), RightWrist = A(-100, 0, 96),
	LeftShoulder = A(-18, -14, -20), LeftElbow = A(156), LeftHip = A(78, 0, -6), LeftKnee = A(-38), LeftAnkle = A(-29),
	RightHip = A(22, 0, 10), RightKnee = A(-74), RightAnkle = A(50) })
pose("LOURD_FRAPPE", A(-18), A(-5, 35, 0), V(0, -0.8, -1.5), { RightShoulder = A(16, 32, -112), RightElbow = A(52), RightWrist = A(-30, 0, -34),
	LeftShoulder = A(16, 40, -60), LeftElbow = A(0), LeftHip = A(100, 0, -4), LeftKnee = A(-50), LeftAnkle = A(-31),
	RightHip = A(-20, 0, 4), RightKnee = A(-28), RightAnkle = A(50) })
pose("BLOC", A(-6), A(0, 15, 0), V(0, -0.3, 0), { RightShoulder = A(24, 34, 74), RightElbow = A(126), RightWrist = A(-90, 0, -74),
	LeftShoulder = A(78, -10, 60), LeftElbow = A(80), LeftHip = A(58, 0, -4), LeftKnee = A(-54), LeftAnkle = A(1),
	RightHip = A(18, 0, 4), RightKnee = A(-58), RightAnkle = A(45) })
pose("DEVIATION", A(-4), A(0, -20, 0), V(0, -0.25, 0), { RightShoulder = A(106, 10, -28), RightElbow = A(0), RightWrist = A(-38, 0, -78),
	LeftShoulder = A(-36, 10, 60), LeftElbow = A(132), LeftHip = A(50, 0, -4), LeftKnee = A(-46), LeftAnkle = A(0),
	RightHip = A(10, 0, 4), RightKnee = A(-48), RightAnkle = A(41) })
pose("CONTRE_GARDE", A(-12), A(0, -30, 0), V(0, -0.6, 0.2), { RightShoulder = A(-30, 40, -20), RightElbow = A(120), RightWrist = A(90, 0, 70),
	LeftShoulder = A(42, -50, 40), LeftElbow = A(82), LeftHip = A(80, 0, -8), LeftKnee = A(-48), LeftAnkle = A(-19),
	RightHip = A(34, 0, 12), RightKnee = A(-82), RightAnkle = A(50) })
pose("CONTRE_FRAPPE", A(-15), A(0, 40, 0), V(0, -0.6, -2), { RightShoulder = A(8, 14, -102), RightElbow = A(12), RightWrist = A(-4, 0, -2),
	LeftShoulder = A(24, 40, -60), LeftElbow = A(0), LeftHip = A(82, 0, -4), LeftKnee = A(-42), LeftAnkle = A(-24),
	RightHip = A(-34, 0, 4), RightKnee = A(2), RightAnkle = A(47) })
pose("TOUCHE", A(12), A(10, 15, 0), V(0, -0.2, 0.3), { RightShoulder = A(20, -44, -2), RightElbow = A(48), RightWrist = A(-68, 0, -88),
	LeftShoulder = A(4, 10, 42), LeftElbow = A(110), LeftHip = A(20, 0, -4), LeftKnee = A(-40), LeftAnkle = A(7),
	RightHip = A(2, 0, 4), RightKnee = A(-48), RightAnkle = A(33) })
pose("GARDE_BRISEE", A(18), A(15, -10, 0), V(0, -0.5, 0.6), { RightShoulder = A(114, -40, -4), RightElbow = A(0), RightWrist = A(-32, 0, 12),
	LeftShoulder = A(60, 0, -18), LeftElbow = A(60), LeftHip = A(46, 0, -6), LeftKnee = A(-82), LeftAnkle = A(17),
	RightHip = A(12, 0, 6), RightKnee = A(-82), RightAnkle = A(50) })
-- Esquives : l'épée reste en garde, le corps se jette dans la direction
local function dash(name, root, offset, legs)
	local j = table.clone(P.GARDE[1])
	j.Root = root
	for k, v in legs do j[k] = v end
	P[name] = { j, offset }
end
dash("ESQ_AVANT", A(-28), V(0, -0.5, 0), { LeftHip = A(70), LeftKnee = A(-80), LeftAnkle = A(30), RightHip = A(-10), RightKnee = A(-60), RightAnkle = A(50) })
dash("ESQ_ARRIERE", A(16), V(0, -0.4, 0), { LeftHip = A(20), LeftKnee = A(-60), LeftAnkle = A(20), RightHip = A(55), RightKnee = A(-85), RightAnkle = A(30) })
dash("ESQ_GAUCHE", A(-6, 0, 22), V(0, -0.4, 0), { LeftHip = A(30, 0, -25), LeftKnee = A(-60), RightHip = A(10, 0, 30), RightKnee = A(-40) })
dash("ESQ_DROITE", A(-6, 0, -22), V(0, -0.4, 0), { LeftHip = A(10, 0, -30), LeftKnee = A(-40), RightHip = A(30, 0, 25), RightKnee = A(-60) })
-- Archer : tir à l'arc (arc dans la main gauche)
pose("TIR", A(-4), A(0, -35, 0), V(0, -0.2, 0), { LeftShoulder = A(90, 0, -15), LeftElbow = A(0), RightShoulder = A(95, 40, 0),
	RightElbow = A(135), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4), RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
Anim.POSES = P

-- Enchaînements : { temps, pose } ; length = durée totale ; upper = seul le haut du corps quand on se déplace
local function clip(length, keys, upper) return { length = length, keys = keys, upper = upper } end
Anim.CLIPS = {
	M1_1 = clip(0.6, { {0, "GARDE"}, {0.1, "M1_1_ARME"}, {0.18, "M1_1_FRAPPE"}, {0.4, "M1_1_FRAPPE"}, {0.6, "GARDE"} }),
	M1_2 = clip(0.6, { {0, "M1_1_FRAPPE"}, {0.1, "M1_2_ARME"}, {0.18, "M1_2_FRAPPE"}, {0.4, "M1_2_FRAPPE"}, {0.6, "GARDE"} }),
	M1_3 = clip(0.6, { {0, "M1_2_FRAPPE"}, {0.1, "M1_3_ARME"}, {0.18, "M1_3_FRAPPE"}, {0.4, "M1_3_FRAPPE"}, {0.6, "GARDE"} }),
	M1_4 = clip(1.05, { {0, "M1_3_FRAPPE"}, {0.16, "M1_4_ARME"}, {0.26, "M1_4_FRAPPE"}, {0.7, "M1_4_FRAPPE"}, {1.05, "GARDE"} }),
	Lourd = clip(1.2, { {0, "GARDE"}, {0.32, "LOURD_ARME"}, {0.45, "LOURD_ARME"}, {0.55, "LOURD_FRAPPE"}, {0.9, "LOURD_FRAPPE"}, {1.2, "GARDE"} }),
	Deviation = clip(0.4, { {0, "BLOC"}, {0.06, "DEVIATION"}, {0.22, "DEVIATION"}, {0.4, "BLOC"} }, true),
	Contre = clip(0.7, { {0, "GARDE"}, {0.08, "CONTRE_GARDE"}, {0.48, "CONTRE_GARDE"}, {0.7, "GARDE"} }),
	ContreFrappe = clip(0.8, { {0, "CONTRE_GARDE"}, {0.09, "CONTRE_FRAPPE"}, {0.55, "CONTRE_FRAPPE"}, {0.8, "GARDE"} }),
	Touche = clip(0.45, { {0, "GARDE"}, {0.06, "TOUCHE"}, {0.3, "TOUCHE"}, {0.45, "GARDE"} }),
	GardeBrisee = clip(1.35, { {0, "BLOC"}, {0.1, "GARDE_BRISEE"}, {1.1, "GARDE_BRISEE"}, {1.35, "GARDE"} }),
	Projete = clip(0.9, { {0, "TOUCHE"}, {0.1, "GARDE_BRISEE"}, {0.7, "GARDE_BRISEE"}, {0.9, "GARDE"} }),
	Esq_Avant = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_AVANT"}, {0.22, "ESQ_AVANT"}, {0.32, "GARDE"} }),
	Esq_Arriere = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_ARRIERE"}, {0.22, "ESQ_ARRIERE"}, {0.32, "GARDE"} }),
	Esq_Gauche = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_GAUCHE"}, {0.22, "ESQ_GAUCHE"}, {0.32, "GARDE"} }),
	Esq_Droite = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_DROITE"}, {0.22, "ESQ_DROITE"}, {0.32, "GARDE"} }),
	Tir = clip(0.6, { {0, "GARDE"}, {0.12, "TIR"}, {0.45, "TIR"}, {0.6, "GARDE"} }),
}
-- Archer : ses attaques de base sont des tirs
Anim.ARCHER = { M1_1 = "Tir", M1_2 = "Tir", M1_3 = "Tir", M1_4 = "Tir" }

local function smooth(x) return x * x * (3 - 2 * x) end
-- Coups secs (vidéo « Sword Combat 2 ») : la frappe part d'un coup puis freine. Armé et retour en garde restent doux.
local function snap(x) return 1 - (1 - x) ^ 3 end
local function isImpact(poseName)
	return string.find(poseName, "FRAPPE", 1, true) ~= nil or string.sub(poseName, 1, 4) == "ESQ_"
		or poseName == "TOUCHE" or poseName == "GARDE_BRISEE" or poseName == "DEVIATION"
end

-- Fenêtre de la frappe (début et fin du passage vers la première pose FRAPPE), en secondes ; nil sans frappe.
-- Sert à la traînée de la lame et au petit pas en avant.
function Anim.strikeWindow(name)
	local c = Anim.CLIPS[name]
	if not c then return nil end
	for k = 2, #c.keys do
		local a, b = c.keys[k - 1], c.keys[k]
		if a[2] ~= b[2] and string.find(b[2], "FRAPPE", 1, true) then return a[1], b[1] end
	end
	return nil
end

-- Pose d'un enchaînement au temps t (nil si terminé)
function Anim.clipPose(name, t)
	local c = Anim.CLIPS[name]
	if not c or t < 0 or t >= c.length then return nil end
	local keys = c.keys
	local i = #keys - 1
	for k = 1, #keys - 1 do
		if t < keys[k + 1][1] then i = k break end
	end
	local a, b = keys[i], keys[i + 1]
	local raw = math.clamp((t - a[1]) / math.max(1e-3, b[1] - a[1]), 0, 1)
	local x = if a[2] ~= b[2] and isImpact(b[2]) then snap(raw) else smooth(raw)
	local pa, pb = P[a[2]], P[b[2]]
	local out = {}
	for _, j in Anim.JOINTS do
		out[j] = (pa[1][j] or CFrame.identity):Lerp(pb[1][j] or CFrame.identity, x)
	end
	return out, pa[2]:Lerp(pb[2], x), c.upper
end

-- Déplacements : garde au repos (respiration), marche, sprint, saut. dir = (droite, avant) dans le repère du perso.
function Anim.locomotion(state, dir, speed, sprinting, airborne, now)
	local base = P.GARDE[1]
	local out = table.clone(base)
	local offset = P.GARDE[2]
	if airborne then
		out.LeftHip, out.LeftKnee, out.RightHip, out.RightKnee = A(55), A(-75), A(20), A(-50)
		return out, offset + V(0, 0.2, 0)
	end
	if speed < 1.5 then -- respiration
		local b = math.sin(now * 2.2)
		out.Waist = base.Waist * A(b * 1.5, 0, 0)
		return out, offset + V(0, b * 0.04, 0)
	end
	local ph = state.phase
	local f, r = dir.Y, dir.X
	local amp = if sprinting then 50 else 32
	local s = math.sin(ph)
	local function legs(side, sgn)
		local sw = s * sgn
		local lift = math.max(0, -math.cos(ph) * sgn)
		out[side .. "Hip"] = A(sw * amp * f + (if sprinting then 15 else 8), 0, sw * amp * r * 0.6)
		out[side .. "Knee"] = A(-12 - lift * (if sprinting then 80 else 45))
		out[side .. "Ankle"] = A(lift * 20)
	end
	legs("Left", 1)
	legs("Right", -1)
	local bob = math.abs(math.cos(ph)) * (if sprinting then 0.25 else 0.12)
	if sprinting then
		local sp = P.SPRINT_HAUT
		for k, v in sp do out[k] = v end
		out.Root = A(-18)
		out.LeftShoulder = sp.LeftShoulder * A(s * 30, 0, 0)
	else
		out.LeftShoulder = base.LeftShoulder * A(-s * 18 * f, 0, 0)
		out.Root = A(-5 - 6 * f)
	end
	return out, offset + V(0, bob - 0.1, 0)
end
P.SPRINT_HAUT = { RightShoulder = A(-40, 80, 0), RightElbow = A(0), RightWrist = A(-90, 0, -48), LeftShoulder = A(-48, -24, 24),
	LeftElbow = A(132), Waist = A(-5, 0, 0) }

-- Prédiction locale : le joueur voit son propre geste sans attendre le serveur (appelée par CombatInput).
-- seen = dernier geste serveur connu au moment de prédire : tout geste serveur plus récent et différent
-- (coup reçu, geste refusé…) remplace la prédiction dans WeaponAnimations.
Anim.predicted = {}
function Anim.predict(character, act)
	Anim.predicted[character] = { act = act, t = workspace:GetServerTimeNow(), seen = character:GetAttribute("ActT") }
end

return Anim

