-- Réglages du jeu. Dans ServerStorage : les joueurs ne peuvent pas lire les recettes secrètes.
local MonsterData = {}

-- Gain = points de mutation par repas
MonsterData.Foods = {
	Viande = { Name = "Viande", Color = Color3.fromRGB(196, 72, 52), Gain = 6 },
	Champignon = { Name = "Champignon étrange", Color = Color3.fromRGB(150, 70, 220), Gain = 7 },
	Batterie = { Name = "Batterie", Color = Color3.fromRGB(250, 210, 40), Gain = 8 },
}

MonsterData.Rarities = {
	Commun = Color3.fromRGB(235, 235, 235),
	Rare = Color3.fromRGB(90, 170, 255),
}

-- Bouli = forme de départ. Première évolution = forme de l'aliment le plus mangé.
MonsterData.Forms = {
	Bouli = { Name = "Bouli", Rarity = "Commun", Ability = "" },
	Croc = { Name = "Croc", Food = "Viande", Rarity = "Commun", Ability = "Morsure" },
	Spora = { Name = "Spora", Food = "Champignon", Rarity = "Commun", Ability = "Nuage de spores" },
	Voltik = { Name = "Voltik", Food = "Batterie", Rarity = "Commun", Ability = "Décharge" },
	Chimere = { Name = "Chimère", Rarity = "Rare", Ability = "Rugissement prismatique" },
}

-- Secret : Chimère arrive rarement par hasard, bien plus souvent avec un régime équilibré
-- (chaque aliment au moins BalancedShare des repas).
MonsterData.ChimereChance = 0.02
MonsterData.ChimereBalancedChance = 0.35
MonsterData.BalancedShare = 0.25

MonsterData.BaseColor = Color3.fromRGB(140, 225, 190)
MonsterData.FoodRespawn = 10 -- secondes avant qu'un aliment repousse
MonsterData.MealCooldown = 0.6
MonsterData.MealsPerLevel = 3
MonsterData.GrowthPerMeal = 0.05
MonsterData.MaxScale = 2.2

return MonsterData
