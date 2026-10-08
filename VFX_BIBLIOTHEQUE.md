# Bibliothèque d'effets de l'utilisateur : `ReplicatedStorage.VFX` (triée le 2026-10-06)

Règle : pour TOUT effet du jeu, utiliser EN PRIORITÉ cette bibliothèque. Cloner l'effet, le placer (`PivotTo` / `CFrame`), puis `:Emit(n)` ou `Enabled = true`, puis le nettoyer avec Debris. Les recettes de `D:\ROBLOX_COMMUN\VFX_ANIMATION.md` servent à régler et déclencher, pas à refaire ce qui existe. Vérifier l'aspect réel par capture avant de choisir.

## Origine et sécurité
- Packs gratuits ajoutés par l'utilisateur dans Workspace, puis rangés ici à sa demande (« trie tout »). Rien de supprimé, sauf les conteneurs devenus vides.
- Aucun script actif. Seul script trouvé : « READ ME!!!! » du pack Yona (uniquement des remerciements), désactivé et rangé dans `Divers.Yona_Vitrine`.
- Avant : environ 2 100 émetteurs tournaient en continu dans Workspace (lag). Dans ReplicatedStorage, ils ne s'affichent pas tant qu'on ne les clone pas dans Workspace.
- Effets reliés entre eux : aucun (vérifié). On peut cloner chaque effet seul.
- Pour regarder un effet dans Studio : le copier (Ctrl+C), le coller dans Workspace (Ctrl+V), puis le supprimer après.

## Catégories (triées automatiquement d'après le nom de l'effet)
| Dossier | Contenu (exemples) | Idées d'usage |
|---|---|---|
| `Auras` | Fire-Aura-01, Water-Aura-01, RNG-Aura-01/02/03, Aura, mannequins Frozen / Poison / Health Dummy | Aura de rareté des monstres à la base, états (gel, poison, soin) |
| `Emotions` | Glowing-Eyes-01, Angry-01, Surprised-01/02, Confused-01, Flamming-Eyes-01 | Humeur au-dessus d'un monstre |
| `Magie` | Charge-01, Charging-VFX-01/02, Shiny-01, Stars-01, Portal-01, Portal-Enter-01, ForceField-01/Break, Shield-01/Break, FancySphere, GlitchBall, BeamRelease, Roar, Projectile… | Éclosion et évolution (Charge, Shiny, Stars), arrivée du marchand (Portal) |
| `Coups` | Slash-01/02, Slashes-01, FancySlash (Light/Dark), Sword-Slash-Impact, Hit-01…05, Punch-01/02/03, Blood-01…07, Block, Arrow-Shot-Cast/Impact, Multislash, 6/8/10smash | Combats PvE et PK |
| `Explosions` | Explosion-01/02, Blast-Explosion-01/02/03, Red/Blue Explosion, Realistic-Explosion-01, FinalExplosion, KiExplosion, AcidExplosion, Flash | Mort d'un boss, gros coups |
| `OndesDeChoc` | CircleShockwave, DecalShockwave, GravityBallShockwave, InwardShockwave, Shockwave(s), GroundSlamEffect, Ground-Crack-01/02, Big-Crack-01, GroundSpikes, rings… | Attaques au sol, arrivée du boss |
| `Feu` | Fire-01…05, Flamethrower-01, FireBall, FloorFire, GroundFlameTrail2, Meteor, Lava-01 | Sorts, boss de feu |
| `Foudre` | Lighting-01/02/03, Lightning, Thunder, ThunderSpark, Electricity Impact, Electro Vfx, electricslam, Golden-Sparks-01/02 | Sorts, impacts |
| `Vent` | Wind-01/02, Tornado-01, SwirlWind, WindSphere, pack Wind (Small Wind, Slightly Bigger wind, Very Light Wind, Anime/Sharp Wind, Template Wind)… | Vitesse, esquive, ambiance |
| `Eau` | Water-01/02, Splash-01, Waterfall-01 | Décor, sorts d'eau |
| `Fumee` | Smoke-01 | Apparition, disparition |
| `Pouvoirs` | Techniques bleu / rouge / violet (noms d'origine tirés de Jujutsu Kaisen : ne PAS reprendre ces noms dans le jeu) | Grosses capacités, boss |
| `Formes` | MeshPart, Cylinder, RenderMesh (formes de base des packs) | Composer des effets |
| `Briques` | Particle Storage, pièces d'émetteurs isolées, Model de PPG | Composer des effets |
| `Textures` | VFX PACK (Textures, More Textures, Kit) ; `Planches` = carreaux montrant une texture (fire flipbook, lightning ring, glow, vortex…) | Réservoir de textures |
| `Divers` | Effets au nom peu parlant (Effect, skill2, General…) ; `PPG_Vitrine` et `Yona_Vitrine` = socles et panneaux d'exposition des packs | À regarder au cas par cas |

## Encore dans Workspace
- `Speed` : ajouté pendant le tri, pas encore vérifié ni rangé.
