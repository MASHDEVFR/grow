# Plan de construction : « Grow a Monster »

Méthode : UNE étape à la fois → je construis → on teste → tu valides → étape suivante.
Règle d'or : une seule personne travaille à la fois (toi + ViralWorker, OU Claude). **Ctrl+S** dans Studio avant chaque passage de main.

Légende : 🎨 = ViralWorker · 🛠️ = Claude · 🎮 = toi (tester)

## Fait
- [x] 🎮 Place créée : `D:\GROW A MONSTER\GrowAMonster.rbxl`
- [x] 🛠️ Étape 0 (prototype) : œuf qui éclot, monstre qui grandit, change de couleur et évolue (Croc, Spora, Voltik, Chimère rare). Testé ✅ — le monstre suivait le joueur : remplacé par la base.

## Étapes (dans l'ordre, une par une ; les choix de chaque partie se font ensemble)
1. [ ] **LA CARTE** (en cours), partie par partie :
   - [x] 1a. Choix de départ : 2 équipes rouges/bleus, 6 + 6 bases, toute la plaque (2 000 × 2 000), forêt fantastique
   - [x] 1b. Plan en blocs d'après le croquis (rouge en haut, bleu en bas) : toute la plaque, zone de combat 800 studs au milieu, 6 bases en arc irrégulier par camp, marqueurs grottes/marchand/forgeron
   - [x] 1b+. Choix du camp à l'arrivée (ROUGES / BLEUS + nombre de joueurs), base libre au hasard, apparition devant sa base → testé à 2 joueurs ✅
   - [x] 1c. Les bases : château (murs, 4 tours, drapeaux de l'équipe, porte vers la place du camp), 10 socles dont 3 débloqués, sur les 12 bases ✅
   - [x] 1c+. Camp protégé : bouclier lumineux sur chaque frontière ; l'autre équipe peut entrer mais perd 25 PV/s (alerte « fais demi-tour ») → testé
   - [ ] (plus tard, quand l'argent existera) Château évolutif façon tycoon, purement esthétique : plus grand, avec des étages, architecture originale + achat des socles 4 à 10
   - [x] Boucliers façon DistanceFade : hexagones qui s'ouvrent (son camp), barrière rouge (camp adverse) ✅
   - [x] Ambiance sonore de la zone de combat (forêt de nuit, fondu à l'entrée/sortie) ✅
   - [ ] 1d. Les grottes
   - [ ] 1e. Emplacements du marchand et du forgeron
   - [ ] 1f. Décor (avec tes VFX et ViralWorker)
1bis. [ ] **SYSTÈME DE MOUVEMENT** (comme la vidéo d'Arczi, en R15), partie par partie :
   - [x] Sprint (Maj / L3 / bouton mobile, vitesse 16 → 28)
   - [x] Corps qui penche (vitesse, virages) + tête et buste qui suivent la caméra → 🎮 à tester à 2 joueurs
   - [x] Verrouillage de caméra sur Alt (vue par-dessus l'épaule, personnage face à l'avant)
   - [ ] Endurance (barre verte) + poussière aux pieds au départ du sprint
   - [ ] Accroupi + ramper
   - [ ] Vie : barre rouge + écran qui rougit ; atterrissages + dégâts de chute
   - [ ] Mort : écran « tu es mort » + compteur ; bulle de protection à la réapparition
   - [ ] 🎨 Animations de mouvement (demande 1 de VIRALWORKER.md, en attente)
2. [ ] 🛠️ **Ma base** : son monstre reste sur un socle et rapporte de l'argent chaque seconde selon sa rareté ; argent affiché à l'écran → 🎮 test
3. [ ] 🛠️ **Évolution dans l'interface** : nourrir et faire évoluer son monstre depuis un menu (mutations, recettes secrètes) → 🎮 test
4. [ ] 🛠️ **Sauvegarde** : argent et monstres gardés quand on revient → 🎮 test
5. [ ] 🛠️ **Combat de base** (qui se bat et comment : à décider à cette étape) → 🎮 test
6. [ ] 🛠️ **PvE façon LoL** : camps de monstres qui réapparaissent + récompenses → 🎮 test
7. [ ] 🛠️ **Boss événementiel** : gros boss à heure régulière, grosses récompenses → 🎮 test
8. [ ] 🛠️ **Marchand** qui apparaît à intervalle régulier avec objets/cosmétiques aléatoires → 🎮 test
9. [ ] 🛠️ **Forgeron** → 🎮 test
10. [ ] 🛠️ **PK + prime** : tuer un joueur pour son stuff, prime sur la tête des PK → 🎮 test à 2 joueurs
11. [ ] 🎨 Vrais modèles (monstres, mobs, boss, marchand, forgeron, décor) + 🛠️ branchement
12. [ ] 🛠️ Boutons tactiles, 🎨 icône et miniatures, 🎮 publier en privé puis en public


## Zone de combat — décor du 07/10/2026
- [x] Style de la référence `map sell tds.rbxl` : blocs à picots, falaises herbeuses, forêt, rivière, cascade et quatre ponts.
- [x] Six espaces dragons et deux espaces mini-boss, fondus dans l'herbe et la forêt, sans arènes, panneaux, nids, cercles de pierres ni chemins dédiés sous `Workspace.Map.ZoneCombat.DecorTDS.Spots` ; chaque modèle possède un repère `Spawn` et les attributs `Kind`, `Radius`, `Occupied`.
- [x] Limites x ±1000 / z ±399 contrôlées ; 624 pièces existantes et scripts préservés.
- [x] Playtest : accès aux huit spots sans saut et traversée du pont testés par PathfindingService ; console vide.
- Décor inséré dans Studio ; sauvegarde locale à effectuer avec Ctrl+S. Aucun dragon ni comportement de combat ajouté.
- Construction et contrôle réexécutable : `tools/build_combat_forest.luau` (si le décor existe, vérifie seulement).

## Végétation et météo — 07/10/2026
- [x] Arbres feuillus texturés, buissons, fougères, herbes et fleurs inspirés de la vidéo Verdant Forest.
- [x] Sol herbeux et chemins de terre, sans spots visibles ; huit repères de spawn conservés.
- [x] Météo fantasy locale : lumière tamisée, nuages, brume basse et bruine légère ; transition vers l'éclairage d'origine au camp.
- [x] Playtest : les huit spawns restent accessibles sans saut ; météo active dans la zone.
- Sources : references/vegetation-assets.md. Ancienne végétation archivée dans ServerStorage.CombatAvantVegetationVideo.
- [x] Retour au camp vérifié : luminosité 3, bruine et nuages météo à 0. Géométrie et huit spawns vérifiés par tools/check_verdant_foliage.luau.
- Erreur indépendante observée pendant le test : MonsterForgeUIController ligne 400, accès à DisplayOrder sur nil ; script existant inchangé.

## Sentiers naturels et eau — 07/10/2026
- [x] Cascade cubique retirée ; anciens chemins droits remplacés par des sentiers sinueux à largeur variable.
- [x] Terrain herbeux natif et touffes supplémentaires, arbres et plantes repositionnés sur le sol.
- [x] Rivière en eau native Roblox, profondeur 20 studs, teinte bleu-vert, reflets et petites vagues ; nage vérifiée en playtest.
- [x] Huit spawns invisibles conservés ; huit accès vérifiés par PathfindingService.
- [x] Berges aménagées à côté des quatre ponts ; sortie de l'eau et retour sur le sol vérifiés en playtest. Anciens éléments et terrain archivés dans ServerStorage.AvantSentiersEtRiviere.
- Scripts : tools/natural_paths_and_swimming.luau, tools/align_river_vegetation.luau ; contrôle : tools/check_verdant_foliage.luau.
- Modifications présentes dans Studio ; Ctrl+S pour sauvegarder le fichier local.

- [x] Huit entrées de combat adoucies : pente progressive sur 55 studs, passage en marchant sans saut testé. Construction et contrôle : tools/smooth_combat_entrances.luau.

## Référence vidéo NVIDIA — 07/10/2026
- [x] Vidéo locale analysée en deux planches et une image de détail, references/video-map-ui.
- [x] Partie 1 : sols à picots en damier, falaises et couleurs cartoon ; cinq biomes visuels : désert, glacier, jungle, sakura, astral.
- [x] Partie 2 : cactus, os, cristaux, palmiers, lianes, braseros, ruines, torii, pétales et étoiles ; spawn clearings et ponts conservés.
- [x] Partie 3 : HUD avec Boutique/Indice à gauche, œuf/patte à droite, compteurs en bas à gauche ; fenêtres ouvrables et fermables, dessin natif des icônes, adaptation à la largeur écran.
- [x] Les quatre fenêtres ont été ouvertes par clic réel en playtest ; les huit spawns restent accessibles par PathfindingService sans saut.
- HUD lit les données réelles : monnaie affichée — si absente. Boutique et œufs indiquent leur indisponibilité ; aucun faux achat.
- Ancien contrôleur GUI et météo sombre désactivés et copiés dans ServerStorage.AvantStyleVideo ; ancien feuillage des biomes y est archivé. La map reprend les éléments visuels observés, les assets de la vidéo ne sont pas récupérés.
- Sources : tools/apply_video_map_style.luau, tools/detail_video_biomes.luau, src/VideoStyleHUD.client.luau. Contrôle : tools/check_video_style.luau.
- Modifications installées dans Studio, Ctrl+S requis pour le fichier local.

## Packs visuels fournis — 07/10/2026
- [x] Spin a Card, Essential UI Pack et YourUiPack examinés ; Free Icon Pack PNG recensé.
- [x] Icônes Boutique/Index/monnaie et motif de fenêtre repris, ombre de panneau ajoutée ; texture à picots Spin a Card appliquée aux sols des biomes.
- [x] Quatre images chargées, taille des boutons et ouverture/fermeture Index vérifiées en playtest. Contrôle tools/check_pack_ui.luau.
- Sources et limites d'import : references/supplied-ui-packs.md. PNG locaux à téléverser avant usage Roblox ; scripts des packs non importés.

## Brainrot / LowPolyMegaPack — 07/10/2026
- [x] Références Steal a Brainrot Map.rbxl et LowPolyMegaPack400.rbxl ouvertes et examinées séparément.
- [x] Huit variantes de matériau réelles Brainrot copiées : Stud, Small Stud, Inlet, Universal, Weld, etc. Couleur et normal maps originales conservées.
- [x] Onze modèles visuels LowPoly reconstruits avec leurs vrais MeshParts : arbres, herbes, rochers, banc, puits. Aucun script du pack importé.
- [x] 235 arbres de combat + 24 arbres de camp, 900 touffes, 71 rochers ; végétation précédente archivée dans ServerStorage.AvantBrainrotStyle.
- [x] Infrastructures : bancs, puits, lanternes, fenêtres ; châteaux existants habillés de matériaux Brainrot, apparitions/socles/équipes conservés.
- [x] Fondu des quatre frontières sur 200 studs : interpolation douce des sols et feuillages, bandes de sol de 8 studs dans les transitions, berges harmonisées.
- [x] Huit spawns accessibles par PathfindingService sans saut ; entrée parcourue sans saut ; nage et sortie de rivière testées après les modifications.
- Scripts : tools/import_brainrot_lowpoly_assets.luau, tools/build_brainrot_style.luau, tools/finish_brainrot_surfaces.luau ; contrôle actuel tools/check_brainrot_style.luau.
- Modèles sélectionnés : references/lowpoly-selected-assets.json. Le rendu reprend les matériaux de la map et les maillages du pack ; la disposition reste celle de GrowAMonster.
- Modifications dans Studio ; Ctrl+S pour sauvegarder localement.

- [x] Dernière demande : 900 touffes d'herbe retirées et archivées, herbe native Terrain remplacée par LeafyGrass sans brins ; sols verts et arbres conservés. tools/remove_grass.luau ; construction mise à jour pour ne plus ajouter de touffes.

- [x] Dernière demande : eau native retirée, eau décorative simple avec fond solide peu profond ; rivière parcourue en marchant, aucun passage à l'état Swimming. Quatre ponts relevés ; ancien terrain conservé dans ServerStorage.AvantEauSimple. tools/install_simple_water.luau.

- [x] Quatre ponts refaits et centrés sur le lit réel de la rivière : tablier 22 studs, légère arche 0.85 stud, rambardes et raccords de chemins continus. Anciennes versions archivées dans ServerStorage.AvantRevuePonts. tools/review_bridges.luau.
- [x] Les quatre traversées validées par PathfindingService sans saut ; pont 320 parcouru avec le personnage, saut désactivé. Aucun blocage.

- [x] Harmonisation fantasy ancienne : bancs/lampadaires et anciens décors disparates archivés dans AvantFantasyAncien. 156 arbres complets adaptés aux biomes, aucun arbre enneigé hors contexte ni couronne sans tronc, désert dégagé. 10 groupes de vestiges en pierre, palettes moins saturées et transitions conservées. Vérification visuelle + tools/check_ancient_fantasy.luau : 8 spawns dégagés, 4 ponts et eau simple conservés. Modifications dans Studio, sauvegarde manuelle Ctrl+S.

- [x] Retrait des 168 morceaux de gros reliefs et des 10 groupes de ruines, plus falaises decoratives externes. Bandes sombres de terrain remplacees par un sol assorti aux biomes et pentes douces continues. 8 entrees verifiees sans marche >0.2 stud. Archive AvantNettoyageBlocs, script tools/remove_blocks_finish_ground.luau. Joints de sol finis dans Studio. Ctrl+S requis.

- [x] Correction utilisateur : falaises du pourtour conservees/restaurees (62 FalaiseDamier + 62 BordHerbe). Seuls les gros reliefs interieurs et les ruines sont retires.

- [x] Correction bord combat : FalaisesBordCombat posees a z +/-392 avec 8 ouvertures. SolBiomesFini remplace par surfaces coplanaires orientees comme les dalles existantes; terrain natif depassant retire sous le sol. Raccord confirme en capture rapprochee, 8 entrees controlees, couverture du sol controlee. Scripts fix_combat_border_and_seams + clear_protruding_ground_seams + finish_uniform_combat_surface. Sauvegarde Studio Ctrl+S.

- [x] Capture utilisateur clarifie le bon bord : restauration des 16 falaises laterales originales x +/-945 (48 pieces avec strates et sommets), pas des blocs interieurs z +/-355. Faux murs FalaisesBordCombat archives. Verification visuelle face au desert. tools/restore_original_side_cliffs.luau.

- [x] Raccords globaux camps/combat : bordures entieres en pente douce de 3.56 a 0.05, rampes et bas-cotes de meme profil, 8 extremites de chemins retaillees et chemins abaisses a 0.02 au-dessus du sol. Ponts abaisses de 0.11 pour raccord. 8450 mesures de surface reussies et vue rapprochee entree validee. Archive AvantRaccordsFinaux. tools/fix_all_border_transitions.luau. Falaises laterales conservees.

- [x] Ancien terrain souterrain de combat retire (herbe/roche residuelles sous la riviere, y -64 a -4). Archive AvantNettoyageSousSol. 48 fonds traversables preserves, voxels du couloir de riviere verifies vides. tools/remove_obsolete_underground_terrain.luau.

- [x] Texture plots Stud Glacier uniformisee sur 8332 surfaces visibles + fondations, couleurs biomes conservees. Chemins reconstruits en 2 unions natives de largeur constante (14), courbes et jonctions sans superpositions, anciennes 326 dalles archivees. Rampes redivisees pour meme largeur de chemin. Acces ponts meme teinte. 584 controles entrees + controle lignes centrales chemins. tools/unify_stud_texture_and_roads.luau et tools/check_unified_stud_roads.luau. Ctrl+S requis.

- [x] Verification finale : 1218 points de parcours valides. Unions decoratives non collidables (le sol plat fournit la collision exacte). 96 berges trouvees a Y=0.7404 au lieu de 3.5, realignees; raccords riviere confirms visuellement. tools/align_river_banks_to_biomes.luau.

- [x] Audit global poursuivi : 2 lignes Neon Frontiere de 2000 studs cachaient une jonction incoherente et ont ete rendues invisibles sans toucher au gameplay (frontiere logique + danger PVP conserves). Selection Studio nettoyee, vue globale propre. Banque textures Stud Glacier et chemins unifies deja controles. Ctrl+S requis.

- [x] Riviere native reconstruite sur toute la largeur x -1000 a 1000, raccordee aux falaises laterales. Eau reelle a Y=3.40625, fond Y=1.6 (profondeur 1.81 stud), berges en pente douce. Anciennes plaques et berges archivees dans AvantRiviereComplete. 500 colonnes d'eau et 5 points de surface verifies; personnage traverse sans sauter ni nager. Scripts rebuild_full_length_shallow_river.luau et check_full_length_shallow_river.luau. Studio courant 5733e45f-98dc-4f52-8a56-3eaa58d8921a. Ctrl+S requis.

- [x] Texture integrale : tous les 9954 objets solides de Workspace utilisent Glacier + Brainrot 2022 Stud Glacier, meme ColorMap/NormalMap et StudsPerTile (0.797). Toutes les anciennes textures de socles, drapeaux, panneaux, murailles, spawns, lits/berges et anneaux remplacees; decal de spawn archive, overrides MeshPart/SpecialMesh retires. 98 fondations cachees retirees de Workspace et conservees dans ServerStorage.AvantTextureIntegrale; gros bloc Zone reduit a une ancre invisible de 1 stud pour son label. Verification de 27889 points de sol avant/apres, aucun trou; controle visuel chemins et base. tools/apply_one_texture_everywhere.luau. Ctrl+S requis.

- [x] Fermeture des ouvertures : 3092 dalles et 4544 morceaux de pentes rendus pleins en gardant exactement leur surface; 500 berges fines remplacees par des WedgePart pleins, fonds de riviere etendus sous les pentes. 32 morceaux de falaises rapproches pour fermer les intervalles. 111889 points de sol + 552 mesures aux entrees verifies, aucune lacune; profondeur et eau preservees. Anciennes berges dans AvantFermetureTrous, autres geometries recuperables via attributs BeforeClosedGroundSize/Frame. tools/close_ground_and_river_gaps.luau. Ctrl+S requis.

- [x] Explorateur organise : 289 Model decoratifs remplaces par Folder pour selectionner chaque piece individuellement, tous les objets deverrouilles. TerrainsBiomes, RaccordsTerrain, Nature classes par biome/type/secteur; arbres et rochers numerotes, ponts, berges, entrees et chateaux ranges. Deux chemins fusionnes decoupes en 134 troncons CSG locaux, tracé conserve; originaux et anciennes sauvegardes regroupes dans ServerStorage.ArchivesCarte. Positions/dimensions/collisions/textures des pieces existantes conservees, 4000 points de sol sans trou, selection individuelle du feuillage confirmee. Douze bases, huit spots et apparitions/boucliers verifies (boucliers controles cote serveur car StreamingEnabled). tools/organize_explorer_individual_parts.luau. Ctrl+S requis.

- [x] Ajout de 240 buissons et 90 rochers dans la zone de combat, positions/tailles/orientations aleatoires independantes et couleurs fondues par biome. 330 placements verifies : au moins 7 studs entre enveloppes de decor, 10 studs de marge aux chemins et zones de spawn, berges degagees. MeshParts individuels non collidables, texture commune conservee, classes dans Nature.Vegetation.<biome>.Buissons/Roches. Controle visuel effectue; tools/scatter_bushes_and_rocks.luau. Ctrl+S requis.

- [x] Deux cascades aux extremites de la riviere, Desert et Astral, dans Riviere.Cascades. Passage ouvert dans 12 morceaux des falaises qui recouvraient la riviere; falaises laterales conservees, originaux dans ArchivesCarte.AvantCascades. Chutes non collidables, ruissellement et brume discrets, ecume et six rochers a texture commune; elements selectionnables individuellement. Cinquante points du lit et six appuis de rochers verifies, deux controles visuels; eau native et profondeur 1.80625 conservees. tools/add_river_end_waterfalls.luau. Ctrl+S requis.

- [x] Correction demandee : les 12 morceaux originaux des collines sont remis integralement. Cascades deplacees sur leur face avant, alimentees par des ruisseaux sinueux au sommet (Desert hauteur 69, Astral 49). Chutes legerement courbes, particules de ruissellement, ecume et brume discretes, rochers uniquement au sommet; ancienne version archivee dans AvantCascadesSurCollines. 27 appuis verifies et deux controles visuels; profondeur de riviere inchangee, pieces individuelles non collidables. tools/restore_hills_and_improve_waterfalls.luau. Ctrl+S requis.

- [x] Rochers autour des cascades : neuf grands affleurements encastres dans les parois existantes et dix pierres au pied, volumes et dispositions differents entre Desert et Astral. Ecoulement libre, rochers de berge hors zones de spawn, aucune collision bloquante; chevauchements entre ajouts et nappes d'eau controles. Texture commune et teintes des biomes conservees, pieces individuelles dans Cascades.<cascade>.Enrochement. Premiere disposition archivee dans ArchivesCarte.PremiersRochersCascades. tools/dress_waterfalls_with_rocks.luau. Ctrl+S requis.

- [x] Reference utilisateur appliquee aux deux cascades : relief en blocs a studs, eperon central, chute principale et secondaire par Beams animes, ecume et gouttelettes natives. Textures de l'exemple officiel Roblox https://create.roblox.com/docs/tutorials/use-case-tutorials/vfx/create-waterfalls chargees avec succes. Eau Terrain inchangee. tools/reference_waterfall_beams.luau.
- [x] Correction des sources : suppression des deux derivations diagonales visibles, departs secondaires recules dans la roche et caches sous des surplombs avec ouvertures; emission parasite au sommet des petites chutes desactivee. Sept galets desormais masques par le relief archives. tools/conceal_waterfall_springs.luau. Controle visuel Studio effectue; mobile non teste. Studio courant c3ea7dfe-408b-40c7-9f0c-d677408d81e3 : GrowAMonster_AutoRecovery_0.rbxl. Enregistrer sous le fichier principal via Ctrl+Maj+S.

- [x] Sol uniquement : 562 plaques a studs ajoutees dans Map.ReliefSol, classees par biome, tailles/orientations/hauteurs variees suivant les references. Relief maximal 0.896 stud (0.3 dans les zones de spawn), sol continu conserve en dessous. Aucun chevauchement avec vegetation, chemins, ponts et cascades; appuis verifies aux quatre coins. Marche sans saut testee sur la plaque la plus haute : 32.84 studs parcourus pour 29.90 requis. Decoration existante inchangee; mobile non teste. tools/add_irregular_ground_relief.luau. Sauvegarde AutoRecovery via Ctrl+Maj+S requise.

- [x] Collines sur tout le perimetre : 72 troncons supplementaires, 216 pieces individuelles dans Map.CollinesPeripheriques, raccordes aux falaises existantes et aux quatre angles. Hauteurs variees, texture commune et transitions de biomes conservees. Front recule a 975 studs pres des bases; aucune intersection avec bases ou vegetation. 1624 controles du pourtour passes, vues globale et d'angle verifiees. 23 arbres de bordure retires a la demande et conserves dans ArchivesCarte.ArbresBorduresRetires; foret de combat conservee. tools/complete_perimeter_hills.luau. Pas de nouveau test en jeu; sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] Plaques de sol rapprochees en tapis irreguliers : les 562 plaques de Map.ReliefSol ont ete conservees, 283 rapprochees vers des groupes du meme biome, avec raccords au contact et passages/ruiviere preserves. Verification Studio : count=562, connected=559, aucun nouveau recouvrement avec les chemins, la vegetation, les entrees, les falaises ou les cascades. tools/connect_ground_plates.luau. Pas de test en jeu necessaire (hauteurs inchangees); sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] Bases et services alignes : les 12 bases restent individuelles et sont placees en deux lignes droites de six, Rouge a z=760 et Bleu a z=-760, avec orientation uniforme. Les 6 points Marchand/Forgeron sont alignes sur deux lignes de service a z=555 et z=-555. Contenu interne, noms, equipes et compteur preserves. tools/align_bases_and_shops.luau. Verification Studio pas de test en jeu; sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] Perimetre autour des bases uniformise en vert : 216 pieces de Map.CollinesPeripheriques recolorees en palette verte, avec sommets plus clairs et strates plus sombres pour garder le relief. Texture studs commune conservee, formes et raccords inchanges. tools/green_perimeter_terrain.luau. Vue globale verifiee dans Studio; pas de test en jeu; sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] EpeeTest : apparence cristal fantasy, prise Grip identite, sauvegardes dans ArchivesCarte. Combo procedural de trois coups reconstruit depuis la video locale Sword Combat 2 (approximation visuelle, pas les donnees originales), poses editables dans ReplicatedStorage.SwordComboPoses, lecture client via Transform compatible AnimationConstraint/Motor6D. Degats serveur 25 synchronises aux coups, trajectoire Trail courte. Animation originale 121077728947595 conservee. Test Play : indices 1/2/3, 75 degats sur trois coups, raccord main erreur 0, reset apres pause, trainee arretee au desequipement. Multijoueur et mobile non testes.
- [x] Joueur test R15 ajoute dans Map.JoueurTest a (0,4,620), devant les bases rouges : 100 PV, barre de vie, reapparition 3 secondes apres defaite. Test Play reel avec EpeeTest : quatre coups le tuent et un nouveau mannequin reapparait avec 100 PV. Source src/TrainingDummy.server.luau. Studio retourne en Edit; sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] Packs fournis integres : arc SKATER STUDIOS (deux meshes exacts, squelette conserve, prise Tool R15, poses procedurales, visee clic droit/L2/bouton mobile, fleches raycast serveur 15 PV, cadence 0.65 s), sprint fusionne dans MovementService (22, drain 10/s, regen 20/s, double-W/Maj/L3/mobile, barre verticale), sept regions adaptees aux biomes/camps avec titre en fondu et volumes editables dans Workspace.Regions. PlayerModule/Animate R6 non importes pour preserver le personnage et l'epee; animations originales conservees. Tests Play passes : une fleche retire 15 PV, doublon/NaN et tir hors equipement rejetes, vitesse visee 8/sprint 22/marche 16, endurance drain et recuperation, nettoyage projectiles, sept annonces et edition volumes. Sons du pack prives et refuses par Roblox : IDs conserves dans attributs OriginalSoundId, SoundId vide en attendant audios autorises; MP3 locaux fournis. Multijoueur/mobile non testes. Sources src/Bow*, SprintClient, MovementService, Regions, RegionSync; import tools/install_supplied_gameplay_packs.luau et tools/finalize_supplied_packs.luau. Sauvegarde AutoRecovery via Ctrl+Maj+S requise.
- [x] Trois projets de combat examines comme references. swordcombatr15 : garde locale R15 (41 images sur 2 s); ANIMEBATTLEGROUNDKIT : deux sequences locales de sabre (46 et 73 images), haut du corps adapte R6 vers R15. anothercombatfile majoritairement R6 : reference seulement. Les IDs distants testes ne chargent pas, aucun script de kit importe. SwordPackClips contient les courbes locales; SwordComboPoses applique la garde calibree, deux attaques, raccords de 0.10/0.14 s, et conserve le troisieme coup de la video. Impacts serveur cales a 0.30/0.50/0.31 s; degats 25 conserves. Tests : 303 poses completes/finies et retour a la garde, trois coups = 75 degats, prise en main erreur 0, trail arrete au desequipement; dernier Play sans erreur de script. Sauvegarde AvantAnimationsPacks_1791451715. Adaptation du haut du corps, pas copie integrale des animations originales; multijoueur/mobile non testes. Studio en Edit; sauvegarde AutoRecovery Ctrl+Maj+S requise.
