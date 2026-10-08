-- Génère sourcemap.json (format Rojo) pour que luau-lsp connaisse l'arbre du jeu.
-- Usage : lune run tools-cloud/sourcemap.luau grow.rbxl src > sourcemap.json
local fs = require("@lune/fs")
local roblox = require("@lune/roblox")
local process = require("@lune/process")
local serde = require("@lune/serde")

local game = roblox.deserializePlace(fs.readFile(process.args[1]))
local srcDir = process.args[2]
local files = {}
for _, entry in serde.decode("json", fs.readFile(srcDir .. "/manifest.json")) do
	files[entry.instance] = srcDir .. "/" .. entry.fichier
end

local function node(inst)
	local n = { name = inst.Name, className = inst.ClassName }
	local file = files[inst:GetFullName()]
	if file then n.filePaths = { file } end
	local children = {}
	for _, c in inst:GetChildren() do table.insert(children, node(c)) end
	if #children > 0 then n.children = children end
	return n
end

local root = { name = "Game", className = "DataModel", children = {} }
for _, s in game:GetChildren() do table.insert(root.children, node(s)) end
print(serde.encode("json", root))
