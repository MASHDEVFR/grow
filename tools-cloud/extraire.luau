-- Sort les scripts ACTIFS d'un fichier .rbxl vers src/ (un fichier par script).
-- Usage : lune run tools-cloud/extraire.luau grow.rbxl src
-- Les archives (ServerStorage.Archives*, ReplicatedStorage.VFX) sont ignorées.
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local serde = require("@lune/serde")

local placePath, outDir = process.args[1], process.args[2]
local game = roblox.deserializePlace(fs.readFile(placePath))

local IGNORES = { "ServerStorage.ArchivesCarte", "ServerStorage.Archives", "ReplicatedStorage.VFX" }
local EXT = { Script = ".server.luau", LocalScript = ".client.luau", ModuleScript = ".luau" }

local function ignored(fullName)
	for _, prefix in IGNORES do
		if fullName == prefix or string.sub(fullName, 1, #prefix + 1) == prefix .. "." then
			return true
		end
	end
	return false
end

local manifest, seen = {}, {}
for _, d in game:GetDescendants() do
	if d:IsA("LuaSourceContainer") then
		local full = d:GetFullName()
		if not ignored(full) then
			assert(not seen[full], "Nom en double : " .. full)
			seen[full] = true
			local rel = string.gsub(full, "%.", "/") .. EXT[d.ClassName]
			local file = outDir .. "/" .. rel
			fs.writeDir(string.match(file, "^(.*)/[^/]+$"))
			fs.writeFile(file, d.Source)
			table.insert(manifest, { fichier = rel, instance = full, classe = d.ClassName })
		end
	end
end
table.sort(manifest, function(a, b) return a.fichier < b.fichier end)
fs.writeFile(outDir .. "/manifest.json", serde.encode("json", manifest, true))
print(#manifest .. " scripts extraits")
