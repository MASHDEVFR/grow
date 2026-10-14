# Projet Roblox : « Grow a Monster » (élevage de créatures + PvP/PvE)

Répondre en français. L'utilisateur débute sur Roblox Studio.
Mémoire commune à tous ses jeux (préférences, pièges, ViralWorker, code de référence) : `D:\ROBLOX_COMMUN\ROBLOX.md`. Avant tout effet ou animation : `D:\ROBLOX_COMMUN\VFX_ANIMATION.md`.
Designs, noms et créatures 100 % originaux.

## Méthode (demande de l'utilisateur, 2026-10-06)
UNE partie à la fois, « comme un pro » : définir la partie → FAIRE LES CHOIX ENSEMBLE (présenter les options avec une recommandation, il choisit) → construire → playtest → il valide → partie suivante (`PLAN.md`). Ne jamais enchaîner plusieurs parties d'un coup ni décider à sa place. Il précise souvent ses idées en cours de route : valider le périmètre avant de coder.
« Retiens tout ce que j'ai dit » : chaque décision va dans le journal ci-dessous, chaque idée non encore décidée dans « À décider ».
Réponses TRÈS courtes, une seule étape à la fois (demande répétée de l'utilisateur, 2026-10-08).

## Travail depuis le cloud (règle de l'utilisateur, 2026-10-08)
Une session cloud n'a pas accès à Roblox Studio. Elle ne livre PAS de .rbxl modifié : elle livre les scripts dans UN fichier
`POUR_CODEX.md` (chemin Explorer, classe, différences + nouveau code complet, tests à faire). L'utilisateur le donne à Codex,
qui a accès à son Roblox Studio et applique lui-même les changements. Dépôt GitHub : `MASHDEVFR/grow` ; outils cloud dans `tools-cloud/`.
Livraison (2026-10-11, « pour l'instant oublie GitHub ») : envoyer `POUR_CODEX.md` directement dans la conversation, sans lien GitHub à télécharger.

## Journal des décisions
- 2026-10-06 : on commence par la CARTE (avant la base, l'économie, etc.).
- 2026-10-06, carte 1a : 2 ÉQUIPES rouges contre bleus ; 6 + 6 = 12 bases (12 joueurs par serveur) ; taille moyenne (≈ 30 s de marche d'un côté à l'autre, ≈ 480 studs à la vitesse 16) ; ambiance FORÊT FANTASTIQUE.
- D'après le croquis : la zone verte du centre = seule zone de combat (PvP) ; les côtés (bases) sont sûrs.
- 2026-10-06 : « suis le plan que je t'ai envoyé, le croquis » → la carte suit le croquis (zone de combat au centre, bases de chaque côté, grottes au bord, marchand/forgeron).
- 2026-10-06 : « je veux que ce soit grand, prends toute la map » → TOUTE LA PLAQUE : x -1000..1000, z -1000..1000 (≈ 1 min 30–2 min de marche d'une base à l'autre ; le choix « taille moyenne » de 1a est remplacé).
- 2026-10-06 : l'utilisateur a TOURNÉ la carte lui-même pour montrer le sens voulu → camp ROUGE en +Z, camp BLEU en −Z, zone de combat = bande au milieu (z −300..300) sur toute la largeur. Toujours garder ce sens.
- 2026-10-06 : « les bases en arc de cercle aléatoire » → 6 bases (140×110) par camp en ARC IRRÉGULIER autour de la place du camp (0, ±340), rayon ≈ 560, ouvert vers la zone de combat ; hasard fixe (graine 7) ; le camp bleu est le MIROIR du rouge (équité). Apparition provisoire (0, 500) côté rouge.
- Marqueurs (gardés aux places où l'utilisateur les a tournés, élargis) : grottes contre les murs du fond (x −600 / 0 / 600, z ±980) ; côté rouge marchand (±900, 480) + forgeron (±900, 380) ; côté bleu marchands seuls (±900, −830).
- 2026-10-06 : « fais plus de zone de combat que d'espace de base » → zone de combat z −600..600 (1 200 studs, 60 % de la carte), chaque camp 400 studs ; arcs de bases plus larges et plats (centre (0, ±170), rayon 700, angles ±8/±24/±40) ; marchand (±900, 780) + forgeron (±900, 680) côté rouge, marchands (±900, −900) côté bleu ; apparition (0, 700). Appliqué et vérifié (aucun chevauchement, capture). Test de l'utilisateur : 1 min 15 pour traverser d'un camp à l'autre.
- 2026-10-06 : « un peu plus petit » (cible ≈ 50 s) → CARTE ACTUELLE (remplace les chiffres ci-dessus) : x −1000..1000 (largeur gardée), z −667..667 ; zone de combat z −380..380 (57 %) ; camps ≈ 287 studs ; bases sur un arc large et doux (rayon 2200, centres x ≈ ±120 / ±360 / ±600, z ≈ ±480 à ±570, hasard graine 7, bleu = miroir) ; grottes z ±652 (x −600 / 0 / 600) ; marchand (±900, 520) + forgeron (±900, 450) côté rouge ; marchands (±900, −620) côté bleu ; apparition (0, 440). Traversée estimée ≈ 55 s (à confirmer par l'utilisateur).
- 2026-10-06 : « réduis pas la carte, réduis la zone de combat, j'ai fait 1 min 10 la zone de combat » → REMPLACE la ligne précédente : toute la plaque (x/z −1000..1000) ; zone de combat z −400..400 (800 studs ≈ 50 s) ; camps 600 studs ; bases en arc autour de (0, ±380), rayon 520, angles ±14/±43/±72 (graine 7, bleu = miroir) ; grottes (x −600/0/600, z ±980) ; marchand (±900, 580) + forgeron (±900, 480) côté rouge ; marchands (±900, −900) côté bleu ; apparition (0, 560). Appliqué et vérifié (aucun chevauchement, capture). C'EST LA CARTE ACTUELLE.
- À trancher en 1e : le croquis ne donne PAS de forgeron aux bleus → avantage rouge avec 2 équipes.
- 2026-10-08, combat à l'épée « comme la vidéo » (`Roblox Studio - Sword Combat 2.mp4`) : CHOISI = traînée blanche large (croissant blanc → bleuté, ≈ 0,22 s), petit pas en avant à chaque coup (plus long sur le 4e et le lourd), coups plus secs (départ rapide, courte pause, retour doux en garde). PAS CHOISI pour l'instant : garde basse jambes écartées, 4e coup en tourbillon. Le rythme des combos (durées des coups, dégâts) ne change pas.
- 2026-10-11 : l'utilisateur a ajouté de nouveaux VFX dans la place (« range-les pour plus tard ») → à vérifier (scripts) et ranger dans `ReplicatedStorage.VFX` + `VFX_BIBLIOTHEQUE.md`, sans les utiliser pour l'instant. Confié à Codex (partie A de `POUR_CODEX.md`), la session cloud ne les voit pas.
- 2026-10-14 : les MONSTRES seront construits en pièces par script, détaillés « comme l'épée et la pioche » (épée `CristalFantasy` : pièces nommées, matériaux et couleurs soignés), pas en modèles importés ni par ViralWorker pour l'instant.

## Effets visuels : utiliser LES SIENS
L'utilisateur a ajouté ses packs d'effets (demande : « utilise les vfx que j'ai mis sur la map, oublie pas »). Ils sont rangés dans `ReplicatedStorage.VFX` par catégorie, catalogue dans `VFX_BIBLIOTHEQUE.md`. Tout effet du jeu part de là en priorité (cloner, placer, émettre, nettoyer). Les modèles gratuits peuvent cacher des scripts : vérifier tout nouveau pack avant de le ranger.

## Cahier des charges « dragons » (enregistré, NON APPLIQUÉ)
`CAHIER_DES_CHARGES_DRAGONS.md` : jeu de dragons, exploration et extraction (2 équipes Gentil/Méchant de 15, forêt centrale PvP, œufs à ramener à la base, incubateur, dragons qui rapportent de l'argent, ferme, mine, forge, World Boss, MVP en 11 étapes, exigences de code et de sauvegarde). L'utilisateur a dit « enregistre ça, applique pas » : ne rien construire à partir de ce document sans sa demande explicite. S'il le demande un jour, signaler d'abord les contradictions avec le concept ci-dessous (monstres façon Brainrot, PK, marchand) au lieu de fusionner en silence.

## Le concept (mis à jour le 2026-10-06)
- Les monstres restent dans la BASE du joueur, sur des socles, façon « Steal a Brainrot » (ils ne suivent PAS le joueur).
- Chaque monstre rapporte de l'argent CHAQUE SECONDE selon sa rareté.
- L'évolution se fait directement dans l'INTERFACE (plus de nourriture à ramasser dans le monde).
- Profondeur conservée : ce qu'on donne au monstre influence ses mutations ; recettes secrètes, bestiaire « ??? / N », pas une pure machine à hasard (les bons choix multiplient les chances).
- PvE façon LoL : camps de monstres qui réapparaissent (récompenses) + gros boss événementiel (plus grosses récompenses).
- Marchand qui apparaît à intervalle régulier, avec des objets/cosmétiques aléatoires.
- Forgeron (rôle à préciser à son étape).
- Système PK : tuer un joueur permet de prendre son stuff ; un PK a une prime sur la tête qui pousse les autres à le chasser.

## Carte (croquis de l'utilisateur, à interpréter librement, pas à copier à 100 %)
Grand rectangle. Au centre, bande verticale verte = zone de combat (chemins, rochers). À gauche 4 bases rouges, à droite 3 bases bleues. Grottes (gris) le long des bords gauche et droit, derrière les bases. Marchands (jaune) et forgeron (violet) en haut et en bas, entre les bases rouges et la zone de combat ; marchands aussi côté bleu (coins haut et bas).

## À décider à l'étape concernée (ne pas inventer)
Rouge/bleu = deux équipes ou simples bases individuelles ; comment on obtient de nouveaux monstres ; qui combat (le joueur, le monstre ?) ; ce que le PK vole exactement ; rôle du forgeron ; contenu du marchand.

## Bases (choix 1c du 2026-10-06)
- Forme : ENCLOS EN MODE CHÂTEAU, améliorable « comme un tycoon » pour accueillir plus de créatures (l'utilisateur a écrit « plus de dragon » : les créatures sont-elles des dragons ? à lui demander, ne pas trancher seul).
- Socles : 10 au maximum ; on COMMENCE AVEC 3, les autres se débloquent avec l'argent ($).
- Construit (2026-10-06) sur les 12 bases : `Map.Bases.<Base>.Chateau` = murs en pierre (12 de haut), 4 tours à créneaux avec drapeau de l'équipe, porte de 24 studs côté place du camp (-Z local), sol pavé ; 10 socles `Socle1..10` (attributs `Index`, `Unlocked`) en 2 rangées de 5, débloqués au départ : 2, 3, 4 (anneau néon de l'équipe), les autres sombres avec 🔒. Panneau du propriétaire monté à 34 studs.
- Camp protégé : un joueur de l'autre camp ne peut PAS entrer dans ton camp ; on ne se bat que dans la zone de combat. FAIT : `Map.Boucliers.CampRouge` (z = 400) et `CampBleu` (z = −400), murs ForceField de la couleur du camp (2000 × 60), groupes de collision `CampRouge`/`CampBleu`/`Rouges`/`Bleus` (chaque bouclier bloque l'autre équipe et les créatures du groupe Default) ; `TeamService` range les pièces du personnage dans le groupe de son équipe. Testé : un rouge passe son bouclier, est bloqué par celui des bleus. Attention : les panneaux DANGER (x = 0, ±375, ±750 sur les frontières) bloquent aussi, ne pas tester à ces x.
- RAPPEL de l'utilisateur (« oublie pas ») : bases ÉVOLUTIVES PUREMENT ESTHÉTIQUES, façon TYCOON, améliorées avec l'argent : le château devient PLUS GRAND, avec des ÉTAGES et une ARCHITECTURE ORIGINALE (pas un château générique). Les socles 4 à 10 s'achètent aussi avec l'argent. À construire quand l'argent existera.
- CHANGEMENT (2026-10-06, « je veux que quand on traverse on perde de la vie, suffisamment pour forcer le demi-tour ») : le bouclier ne BLOQUE PLUS les joueurs adverses ; dans le camp adverse on perd 25 PV/s (mort en 4 s), alerte rouge « CAMP ENNEMI — FAIS DEMI-TOUR » (LocalScript `CampWarning`, attribut joueur `CampEnnemi` posé par `TeamService`). Les boucliers bloquent toujours les créatures (groupe Default). Appliqué et testé : un bleu traverse le bouclier rouge, sa vie tombe (100 → 40 en ~2,5 s), alerte affichée ; en ressortant les dégâts s'arrêtent. Réglages en haut de `TeamService` (ENEMY_CAMP_DPS = 25, CAMP_BORDER_Z = 400).
- Look des boucliers (2026-10-06, « je veux que le mur soit comme ça » + fichier `DistanceFade.rbxm` de l'utilisateur ; « quand c'est sa base le bouclier s'ouvre de façon moderne ») : module `ReplicatedStorage.DistanceFade` (xander22, audité : visuel client seulement, sûr) ; `Map.Boucliers` = Model PERSISTANT (StreamingEnabled), parties invisibles ; LocalScript `ShieldFade`. Références : 4 vidéos de l'utilisateur (hexagonbarrier, forcefield, redbarrier, transparentparts) copiées + planches dans `references/barrieres/`. CHOIX de l'utilisateur : bouclier ADVERSE = « BARRIÈRE ROUGE » (fond rouge (255,40,70) sans texture, monte de 30 → 4 studs) ; bouclier de SON camp = HEXAGONES de la couleur de son équipe qui apparaissent puis s'élargissent et s'EFFACENT en passant (25 → 3 studs). Texture d'hexagones dessinée par Claude (`references/textures/hex.py`, contours blancs + halo sur fond transparent, 512 × 591, raccord parfait) et envoyée sur le compte de l'utilisateur avec son accord : `rbxassetid://74713131719476` (TextureSize 8 × 9,24). Testé en capture (hexagones bleus, barrière rouge). Les textures de la boutique essayées (18281944423, 13935299943) sont pleines (fond blanc) : inutilisables pour cet effet.
- Vol (pour l'étape PK) : on ne peut voler QUE dans la zone de combat, et seulement ce qui n'est PAS SÉCURISÉ dans la base (« la boîte »). Si le porteur est tué : CHANCE de lâcher l'objet, pas obligatoire (pas 100 %).

## Ambiance sonore (2026-10-06, « mets cette ambiance dans la zone de combat » + tutoriel « Sound Ambience System »)
- Tutoriel (planches dans `references/ambiance/`) : dossier `Workspace.Areas` de zones (Part) contenant chacune un Sound + LocalScript `AmbienceHandler` qui joue le son de la zone où l'on est (Facility / Forest / Party). Son système n'est donné que via Discord → refait nous-mêmes.
- Son « Forest » du tutoriel = 5356133579 « Scary Forest Ambience » (MoIitor) : PRIVÉ, ne se charge pas dans notre jeu. Remplacé par 9112799929 « Jungle Ambience 1 » de ProSoundEffects (nuit, oiseaux lointains, insectes, grillons, BOUCLE, 36 s, chargement vérifié). Autre choix vérifié : 9114891426 (41,6 s).
- FAIT : LocalScript `CombatAmbience` (StarterPlayerScripts) : Sound `SoundService.AmbianceZoneCombat` en boucle côté joueur. Retour utilisateur « un tout petit peu moins fort + un dégradé quand je m'approche » → volume 0,4 dans la zone, DÉGRADÉ sur les 80 studs avant la zone (réglages VOLUME / RAMP en haut du script). Testé : 100 studs avant 0,00 / 60 → 0,10 / 20 → 0,30 / dans la zone 0,40.

## Déplacement (2026-10-06)
- Sprint : maintenir Maj / L3 / bouton « Sprint » sur mobile (`StarterPlayerScripts.SprintClient`, ContextActionService) → RemoteEvent `Remotes.Sprint` (true/false) → `ServerScriptService.MovementService` fixe `WalkSpeed` 16 → 28 (vitesse calculée à CE SEUL endroit). `StarterPlayer.EnableMouseLockOption = false` (Maj). Testé : 16 → 28 → 16.
- Animations de mouvement : l'utilisateur n'aime pas celles de Roblox. Choix : ViralWorker fait TOUS les mouvements, FLUIDES, style jeu de combat anime « comme VV: Ultimatum » (demande 1 de `VIRALWORKER.md`). Il dépose `ReplicatedStorage.Animations.Joueur.<Repos|Marche|Sprint|Saut|Chute|Recul|Gauche|Droite>`. Recul/Gauche/Droite ne se voient que si le personnage reste face à l'avant (caméra verrouillée façon VV) : avec la caméra Roblox normale il se tourne vers où il marche. Choix de caméra à faire avec l'utilisateur au moment de brancher. PAS ENCORE BRANCHÉ : quand elles arrivent, remplacer idle/walk/run/jump/fall du script Animate et jouer « Sprint » quand l'attribut `Sprinting` est vrai.

## Mouvement du corps (fait le 2026-10-06, choix « rester en R15 »)
- `StarterPlayerScripts.BodyMotion` (refait d'après l'objet R6 audité, non utilisé) : pour tous les personnages R15, le buste penche vers l'avant selon la vitesse (−10° en marche, −17,5° en sprint, mesuré), sur le côté en pas chassé et dans les virages ; la tête (70 %) et le buste (30 %) tournent vers où regarde la caméra, sauf si la caméra fait face au personnage. Gère Motor6D (C0) ET AnimationConstraint (Attachment0.CFrame) : nos avatars ont des AnimationConstraint.
- Regard des autres : le client envoie `Remotes.Regard` (Vector3, ~7/s si changé) → `MovementService` vérifie (type, NaN, ≤ 10/s) et pose l'attribut `Regard` sur le personnage.
- Verrouillage de caméra (« shift lock ») sur ALT (l'utilisateur a dit Ctrl puis « non alt ») : notre propre `StarterPlayerScripts.CameraLock` (repris du Graal), désactivé au départ, Alt gauche/droit = verrouille/déverrouille : souris au centre, vue par-dessus l'épaule (CameraOffset 1.75, 0.6, 0), AutoRotate coupé, personnage face à la caméra. Testé (2 appuis Alt). Le verrouillage intégré de Roblox n'est PAS utilisé (`EnableMouseLockOption = false`) : il dépend du réglage « Shift Lock Switch » de chaque joueur et ses touches sont dans `StarterPlayer.PlayerModule.InputContexts.CameraContext.MouseLockSwitchAction` (Maj gauche/droite).
- PAS ENCORE TESTÉ à 2 joueurs (voir la tête/le buste de l'autre bouger). Pas fait : pieds sur les marches (IK) — inutile tant que la carte est plate.

## Référence de mouvement donnée par l'utilisateur (« comme ceci », 2026-10-06)
Vidéo « [Free] Movement System (Ultimate Version) » d'Arczi (copie + planches 1 image/s dans `references/movement/`). Contenu, dans l'ordre :
0:04 déplacement réaliste 8 directions (le corps penche, rotation douce, animations de pas de côté, transitions propres) ;
0:15 sprint réaliste (pas de sprint en arrière, léger penché au départ, poussière aux pieds au départ, posture dynamique, barre d'ENDURANCE verte en bas à gauche) ;
0:28 accroupi + ramper (transitions douces) ; 0:43 pieds qui s'adaptent aux marches (IK) ;
0:56 vie réaliste (écran qui rougit avec du sang, barre de vie rouge en bas à gauche) ;
1:04 atterrissages petit/moyen/lourd + dégâts de chute selon la hauteur + effet d'impact ;
1:20 écran de mort « YOU DIED » + compteur de morts ; 1:30 bulle bleue de protection à la réapparition.
Téléchargement = .rbxm via Linkvertise (lien de pub) : Claude ne le télécharge pas ; si l'utilisateur l'ajoute lui-même dans Studio, VÉRIFIER TOUS SES SCRIPTS avant de l'utiliser.
L'utilisateur a pris à la place l'objet de la boutique 112751297190553 « Dynamic Animations R6 Directional IK Camera » (DarkFire_Ninja), inséré en quarantaine dans `ServerStorage.Quarantaine_DynamicAnimations` (scripts en bac à sable). AUDIT FAIT : 6 scripts lus en entier, rien de malveillant. Contenu : 8 directions + penché + tête/buste qui suivent la caméra + pieds sur les marches (IK) ; R6 UNIQUEMENT (Torso, Neck, RootJoint, Right/Left Hip) ; relais réseau sans contrôle (`Camera2` renvoie à tous ce que le client envoie toutes les 0,1 s : ajouter une vérification des types si on l'installe). Ne fait PAS : sprint/endurance, accroupi, vie, atterrissage, mort. Installation prévue par l'auteur : AnimateWork → StarterCharacterScripts, Camera1 → StarterPlayerScripts, Camera2 → ServerScriptService, AnimationSettings/OnClient/OnServer → ReplicatedStorage.
DÉCISION (2026-10-06) : l'utilisateur télécharge ce système et l'insère dans Studio ; Claude vérifie les scripts puis l'adapte (TeamService, MovementService/sprint, CharacterAutoLoads=false). Il veut les 4 groupes : mouvement 8 directions + sprint/endurance, accroupi + ramper, vie + chutes, mort + réapparition. La demande ViralWorker n°1 (animations) est EN ATTENTE : le système apporte peut-être ses animations. Piège : des animations publiées par un autre créateur ne se jouent pas dans notre jeu → il faudra sans doute les republier (tutoriel inclus dans le .rbxm selon la vidéo).

## Choix du camp (fait le 2026-10-06, demande : « on sélectionne dès qu'on arrive, bleu ou rouge, on apparaît devant la base s'il y a personne, nombre de joueurs en bas des sélections »)
- `Players.CharacterAutoLoads = false` : écran `StarterPlayerScripts.TeamSelect` (ROUGES / BLEUS, « n / 6 joueurs » sous chaque bouton, « COMPLET » si plein, vue de la carte derrière, manette gérée).
- `ServerScriptService.TeamService` : RemoteFunction `ReplicatedStorage.Remotes.ChooseTeam` (argument "Rouge"/"Bleu" → ok, message). Vérifie camp valide, pas déjà choisi, base libre ; base libre AU HASARD (attribut `OwnerId` sur la base, `BaseName` sur le joueur, panneau « Base de <pseudo> ») ; `player.RespawnLocation` = `SpawnLocation` « Apparition » invisible devant la base ; réapparition manuelle après la mort (`LoadCharacter` après `Players.RespawnTime`) ; base libérée au départ du joueur.
- Teams : `Teams.Rouges` (Really red) et `Teams.Bleus` (Really blue), attribut `Max` = nombre de bases du camp (publié par le serveur : avec StreamingEnabled, le client ne voit pas les bases lointaines → ne JAMAIS compter des objets lointains côté client).
- Testé : écran affiché, choix Bleus → base Bleu3 attribuée, panneau renommé, apparition devant la base, aucune erreur. Test à 2 joueurs (compteur + réapparition) validé par l'utilisateur (« ok », 2026-10-06). Pas testé : camp complet (il faut 7 joueurs).

## Technique
- Réglages et recettes secrètes : `ServerStorage.MonsterData` (hors de portée des joueurs). Le serveur décide de tout ; l'interface lit des attributs sur le joueur.
- `ServerScriptService.MonsterService` (version de l'étape 0, monstre qui suit le joueur) : à adapter à l'étape 1. Réutilisable tel quel : construction des formes (Bouli, Croc, Spora, Voltik, Chimère), couleur selon les aliments, choix de l'évolution, effets d'évolution et d'éclosion (textures des tutos).
- `Workspace.Map` = carte du croquis (blockout 1b). L'ancienne prairie de l'étape 0 est rangée dans `ServerStorage.Archives.Etape0_Prairie`. `MonsterService` est DÉSACTIVÉ (il attend l'ancienne carte et fait suivre le monstre) : à adapter à l'étape « Ma base ».
- Sauvegarde DataStore nécessaire (argent, monstres) : prévue dans `PLAN.md`.

## Avancement
- Place de travail ACTUELLE (2026-10-11, vue dans Studio) : `D:\GROW A MONSTER\GrowMonsterV2 (2).rbxl`. Avant : `grow.rbxl` (8/10), `GrowAMonster.rbxl` (6-7/10).
- Étape 0 testée (playtest sans erreur) : œuf qui éclot, monstre qui suit, 3 aliments, croissance, couleur, mutation, évolution en Spora vérifiée en capture. Remplacée par le nouveau concept.
