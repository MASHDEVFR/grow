# Corrections faites dans le cloud — 8 octobre 2026

Base : le `grow.rbxl` envoyé le 8/10 (version Codex : combo de 4 coups, lourd, garde, parade, contre, esquive, arc main gauche).
À donner à Codex : `POUR_CODEX.md` (les 9 scripts, différences + code complet). `grow.rbxl` reste l'original :
les sessions cloud ne livrent plus de place modifiée (règle de l'utilisateur, voir `CLAUDE.md`).

**9 scripts modifiés, rien d'autre.** Vérifié : seuls les 3 blocs « Source » du fichier changent ; objets (66 454),
animations (AnimationId) et les 47 autres scripts (archives comprises) sont identiques octet pour octet.
**Rien n'a pu être testé en jeu** (pas de Roblox Studio dans le cloud) : relu, analysé avec luau-lsp, sans erreur.

## Ce qui a changé

1. **Le combat répond tout de suite (prédiction locale).** `EpeeTest.CombatInput` joue M1, Lourd, Contre et Esquive
   dès l'appui, avec le même calendrier que `EpeeCombatServer` ; `WeaponAnimations` affiche la prédiction ;
   `ServantAnimations.predict` retient le dernier geste serveur connu (`seen`). Tout geste serveur plus récent et
   différent (coup reçu, geste refusé) remplace la prédiction. Le serveur reste seul juge des dégâts.
   Avant : on attendait l'aller-retour réseau, et le début du geste (l'armé) était sauté en ligne.
2. **Esquive jouée par le client** (`CombatInput`) : avant, la LinearVelocity était créée par le serveur et le bond
   partait en retard. Le rayon anti-mur ignore maintenant ce qui ne bloque pas (buissons, volumes invisibles).
3. **Tampon de 0,15 s** (serveur et client) : un clic juste avant la fin d'un geste est joué à la fin, au lieu
   d'être perdu. Marge réseau de 0,1 s sur les recharges du contre et de l'esquive.
4. **Garde tenue pendant un geste** : elle se lève dès que le geste est fini (avant : il fallait relâcher et
   rappuyer). On ne peut pas attaquer tant que la garde est tenue.
5. **Étourdissement visible du client** : `GrowCombat.stun` publie aussi `StunEndT` (heure serveur), pour ne pas
   prédire un geste interdit.
6. **Posture** : elle redescend dans une seule boucle de `GrowCombat`, pour tout le monde (avant : seulement
   quand l'épée était en main).
7. **Arc** : les flèches passent par `Combat.damageTarget` (plus de tir allié, personne n'est touché dans un camp ;
   esquive, garde et contre comptent ; le touché déclenche la réaction « Touche »). Une flèche en vol est
   nettoyée même si le tireur meurt. Sans viser, le haut du corps suit la marche normale (avant : figé).
8. **CameraLock** ne remet plus `AutoRotate` à chaque image : en visant à l'arc en marchant, le personnage tremblait.
9. **BodyMotion** : retour en douceur à la pose de repos quand on sort une arme (avant : à-coup) ; s'adapte quand
   l'apparence de l'avatar remplace ou déplace les articulations (avant : buste ou tête pouvaient être décalés).
10. **R15Characters** : les animations de l'avatar sont mises à 0 dans sa description, sinon l'apparence appliquée
    après coup écrasait `AnimationDefaults` (idle privé qui ne charge pas). Apparence lue une fois par joueur.
11. Commentaires : `AnimationClient` (n'existe pas) → `WeaponAnimations`.

## Animations de combat façon vidéo « Sword Combat 2 » (2e série, choix de l'utilisateur)

12. **Traînée blanche** : `WeaponAnimations` règle `CombatTrail` (croissant blanc → bleuté, Lifetime 0,22, LightEmission 1,
    Brightness 2, s'affine vers la queue) et l'allume pendant le vrai passage de la lame (`Anim.strikeWindow`).
13. **Petit pas en avant** pendant la frappe (`CombatInput.lunge`) : 0,12 s à 20 studs/s (≈ 2,4 studs) pour les coups 1 à 3,
    0,14 s à 30 pour le 4e, 0,16 s à 34 pour le lourd ; seulement au sol, jamais à travers un mur ou un personnage.
14. **Coups secs** : dans `ServantAnimations.clipPose`, le passage vers une pose de frappe (et réactions, esquives,
    déviation) part d'un coup et freine (courbe cubique) ; armé et retour en garde restent doux. Lissage pendant un
    geste plus court (50 au lieu de 32).
15. **Plus de saut de pose** : chaque geste part de la pose réellement affichée (`r.from` dans `WeaponAnimations`),
    par exemple le 2e coup lancé après le retour en garde.
Rythme des combos et dégâts inchangés. Pas choisi pour l'instant : garde basse, 4e coup en tourbillon.

## À tester (Play, puis test à 2 joueurs)

- Épée : 4 coups enchaînés, lourd (T), contre (F), esquive (Q) dans les 4 directions, garde (clic droit) tenue pendant un coup.
- Arc : marcher sans viser (bras qui balancent), viser en marchant (pas de tremblement), tirer sur le mannequin.
- À 2 joueurs : une flèche ne blesse pas un coéquipier ; personne n'est touché dans un camp.
- Avatar : tête et buste bien en place après l'apparition, idle normal.

## Pas fait, à décider

- `ZoneName` (HUD) et `Regions` affichent tous deux le nom du biome en haut de l'écran : en garder un ?
- Scripts désactivés encore dans StarterPlayerScripts (`SwordCombo`, `BowPose`, `DragonWeather`,
  `MonsterForgeUIController`) et modules inutilisés `SwordComboPoses` / `SwordPackClips` (≈ 120 Ko envoyés à chaque
  joueur) dans ReplicatedStorage : les ranger dans `ServerStorage.ArchivesCarte` ?

## Outils (dossier `tools-cloud/`)

- `extraire.luau` (Lune 0.10.5) : sort les scripts actifs vers `src/` + `manifest.json`.
- `sourcemap.luau` : arbre du jeu pour `luau-lsp analyze`.
- `patch_sources.py` (lz4, zstandard) : remet les scripts de `src/` dans le .rbxl en ne touchant qu'aux blocs « Source ».
  Ne pas réécrire la place entière avec Lune : il convertit `AnimationId` en `AnimationContent`.
