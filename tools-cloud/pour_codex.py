"""Génère POUR_CODEX.md : les scripts de src/ qui diffèrent de l'état d'origine (commit BASE), avec chemin Explorer,
classe, différences et nouveau code complet. Usage : python tools-cloud/pour_codex.py (depuis la racine du dépôt)."""
import json
import subprocess

BASE = "b40c0a8"  # grow.rbxl reçu le 8/10 (version Codex), scripts extraits tels quels
EXPLAIN = {
    "StarterPack/EpeeTest/CombatInput.client.luau": "le geste part tout de suite (prédiction) ; petit pas en avant à chaque coup ; le bond d'esquive est joué ici",
    "StarterPlayer/StarterPlayerScripts/WeaponAnimations.client.luau": "traînée blanche façon vidéo ; chaque geste part de la pose actuelle ; coups moins amortis ; joue la prédiction ; arc naturel sans viser",
    "ReplicatedStorage/ServantAnimations.luau": "coups secs (frappe qui part d'un coup) ; strikeWindow() ; predict() retient le dernier geste serveur",
    "StarterPack/EpeeTest/EpeeCombatServer.server.luau": "tampon de clic 0,15 s, garde tenue relevée à la fin du geste, plus de bond côté serveur",
    "ServerScriptService/GrowCombat.luau": "StunEndT (heure serveur) ; posture récupérée pour tous ; commentaires corrigés",
    "StarterPack/Arc/BowServer.server.luau": "flèches via Combat.damageTarget (pas de tir allié, pas de dégâts dans les camps) ; flèche nettoyée",
    "StarterPlayer/StarterPlayerScripts/BodyMotion.client.luau": "retour en douceur en sortant une arme ; s'adapte à l'apparence de l'avatar",
    "StarterPlayer/StarterPlayerScripts/CameraLock.client.luau": "ne force plus AutoRotate à chaque image (tremblement en visant à l'arc)",
    "ServerScriptService/R15Characters.server.luau": "animations de l'avatar mises à 0 (gardent AnimationDefaults) ; apparence lue une fois",
}
HEADER = """# Pour Codex : ranger les nouveaux VFX + 9 scripts à mettre à jour dans Grow a Monster

Préparé par Claude (session cloud, sans accès à Roblox Studio). **Ce fichier remplace tout ancien `POUR_CODEX.md`.**
**Place de travail : `D:\\GROW A MONSTER\\GrowMonsterV2 (2).rbxl`** (celle ouverte dans Studio au 11/10) : travaille dedans.
Commence par une sauvegarde de la place dans `D:\\GROW A MONSTER\\backups\\` (comme d'habitude).

## Partie A : ranger les nouveaux VFX pour plus tard (demande du 11/10)

L'utilisateur a ajouté de nouveaux effets dans la place. **Ne les utilise nulle part pour l'instant** : range-les,
comme le tri du 6/10 (voir `VFX_BIBLIOTHEQUE.md`).

1. Repère les nouveaux effets (sans doute dans `Workspace`, hors `Map`, `Regions`, `Projectiles` et `Map.JoueurTest`),
   plus `Workspace.Speed`, resté non rangé depuis le 6/10. Ne déplace rien qui fait partie de la carte.
2. Sécurité : lis chaque Script, LocalScript et ModuleScript qu'ils contiennent, désactive-les tous, et signale à
   l'utilisateur tout ce qui est suspect (`require` d'un numéro, `getfenv`, `loadstring`, `HttpService`,
   `MarketplaceService`, `TeleportService`, scripts cachés). Aucun script actif dans la bibliothèque.
3. Range chaque effet dans `ReplicatedStorage.VFX`, dans la catégorie qui correspond à son nom (Auras, Emotions, Magie,
   Coups, Explosions, OndesDeChoc, Feu, Foudre, Vent, Eau, Fumee, Pouvoirs, Formes, Briques, Textures, sinon Divers).
   Garde les noms d'origine (suffixe `_2` si le nom existe déjà). Ne supprime rien, sauf les conteneurs devenus vides.
4. Vérifie qu'aucun émetteur ne tourne encore dans `Workspace` en dehors de la carte (lag).
5. Ajoute les nouveaux effets au tableau de `VFX_BIBLIOTHEQUE.md` (dossier, noms, idée d'usage, date).

## Partie B : 9 scripts (si ce n'est pas déjà fait)

Première série de corrections ET animations de combat façon vidéo « Sword Combat 2 ».
Base : `grow.rbxl` du 8/10 (combo de 4 coups, garde, parade, contre, esquive, arc main gauche).
Les scripts de `GrowMonsterV2 (2).rbxl` ont pu changer depuis : compare chacun avant de le remplacer (règle du point 2).
Si les 9 scripts sont déjà identiques au « Nouveau code complet » ci-dessous, il n'y a rien à faire : passe au point 5.

1. (sauvegarde déjà faite au début)
2. Pour chacun des 9 scripts ci-dessous (chemin Explorer indiqué) :
   - s'il est identique à la version d'origine (le code sans les lignes `+` des différences) ou à la version d'un ancien
     `POUR_CODEX.md` → remplace **tout** son contenu par le « Nouveau code complet » ;
   - s'il a été modifié autrement depuis → applique seulement les **différences**, à la main.
3. Ne touche à rien d'autre (hors partie A : aucun objet, aucune propriété, aucune animation) ; la traînée est réglée par script.
4. Play, console sans erreur, puis teste :
   - épée : 4 coups enchaînés → traînée blanche en croissant, petit pas en avant à chaque coup (plus long au 4e et au lourd),
     coups secs puis retour doux en garde, aucun saut de pose entre deux coups ;
   - lourd (T), contre (F), esquive (Q) dans les 4 directions, garde (clic droit) tenue pendant un coup ;
   - le pas en avant ne fait pas traverser `Map.JoueurTest` ni un mur ;
   - arc : marcher sans viser (bras qui balancent), viser en marchant (pas de tremblement), tirer sur `Map.JoueurTest` ;
   - si possible à 2 joueurs : une flèche ne blesse pas un coéquipier ; personne n'est touché dans un camp (|z| > 400).
5. Note le changement dans `CLAUDE.md` / `PLAN.md`, puis Ctrl+S.

## Résumé des changements
"""
WHY = """
Pourquoi en bref : le joueur attendait l'aller-retour réseau avant de voir son coup ; l'esquive partait en retard ;
des clics étaient perdus ; les flèches ignoraient les règles du combat ; CameraLock et l'arc se battaient pour
`AutoRotate` ; BodyMotion faisait un à-coup en sortant une arme. Animations (choix de l'utilisateur d'après la vidéo) :
traînée blanche, petit pas en avant, coups secs. Rythme des combos et dégâts inchangés ; le serveur reste seul juge
des dégâts. Le client lit le nouvel attribut `StunEndT` (heure serveur) pour ne pas prédire un geste pendant un étourdissement.
"""

manifest = {e["fichier"]: e for e in json.load(open("src/manifest.json", encoding="utf-8"))}
changed = subprocess.run(["git", "diff", "--name-only", BASE, "--", "src"], capture_output=True, text=True).stdout.split()
changed = [f[len("src/"):] for f in changed if f != "src/manifest.json"]
assert sorted(changed) == sorted(EXPLAIN), f"liste à mettre à jour : {sorted(changed)}"
order = list(EXPLAIN)
out = [HEADER]
out += [f"- `{manifest[f]['instance']}` ({manifest[f]['classe']}) : {EXPLAIN[f]}" for f in order]
out.append(WHY)
for i, f in enumerate(order, 1):
    e = manifest[f]
    diff = subprocess.run(["git", "diff", "-U2", BASE, "--", "src/" + f], capture_output=True, text=True).stdout
    diff = diff[diff.index("@@"):]
    code = open("src/" + f, encoding="utf-8").read()
    out.append(f"\n---\n\n## {i}. `{e['instance']}` ({e['classe']})\n\n{EXPLAIN[f][0].upper() + EXPLAIN[f][1:]}.\n")
    out.append("### Différences (`-` = ancien, `+` = nouveau)\n\n```diff\n" + diff.rstrip("\n") + "\n```\n")
    out.append("### Nouveau code complet\n\n```lua\n" + code.rstrip("\n") + "\n```\n")
open("POUR_CODEX.md", "w", encoding="utf-8").write("\n".join(out))
print("POUR_CODEX.md :", len(order), "scripts")
