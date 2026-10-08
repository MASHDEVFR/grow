# Demandes à ViralWorker — Grow a Monster

Colle UNE demande à la fois dans ViralWorker. Après chaque demande : vérifie le résultat dans l'Explorer, puis **Ctrl+S**.
Travaille dans la fenêtre Studio de `D:\GROW A MONSTER\GrowAMonster.rbxl`.
Quand c'est fini, dis à Claude : « ViralWorker a fini la demande X ». Claude vérifie et branche.

---

## Demande 1 : tous les mouvements du joueur

```
Crée les animations R15 de TOUS les mouvements du personnage du joueur, pour remplacer celles de Roblox (je ne les aime pas).
Style : jeu de combat anime (dans l'esprit de VV: Ultimatum), nerveux et TRÈS FLUIDE : transitions douces entre les mouvements, aucun à-coup, boucles parfaites (la dernière image raccorde avec la première). Original, ne copie pas les animations Roblox. Ne modifie aucun script.

1) "Repos" (en boucle, ≈ 3 s) : debout en garde détendue, poids sur une jambe, légère respiration des épaules, bras relâchés.
2) "Marche" (vitesse 16, en boucle, 2 pas ≈ 0,6 s) : petite course légère, buste penché en avant ≈ 15°, tête droite, bras pliés à 90° près du corps qui balancent en opposition des jambes, petit rebond à chaque pas.
3) "Sprint" (vitesse 28, en boucle, 2 pas ≈ 0,45 s) : course rapide et agressive, buste très penché en avant ≈ 35°, tête droite, bras tendus en arrière le long du corps légèrement écartés, grandes foulées genoux hauts, aucun balancement gauche-droite.
4) "Saut" (une fois, ≈ 0,4 s) : impulsion dynamique, genoux qui remontent, bras qui accompagnent vers le haut.
5) "Chute" (en boucle) : corps groupé, bras légèrement écartés pour l'équilibre, jambes prêtes à atterrir.
6) "Recul" (vitesse 16, en boucle) : marche arrière rapide en restant face à l'avant, buste droit, pas courts et précis, garde légère.
7) "Gauche" (vitesse 16, en boucle) : pas chassés vers la gauche en restant face à l'avant, genoux fléchis, garde légère.
8) "Droite" (vitesse 16, en boucle) : pas chassés vers la droite en restant face à l'avant, genoux fléchis, garde légère.

Publie les animations, puis range chacune comme un objet Animation (avec son AnimationId publié) dans :
ReplicatedStorage > dossier "Animations" > dossier "Joueur", avec EXACTEMENT ces noms : "Repos", "Marche", "Sprint", "Saut", "Chute", "Recul", "Gauche", "Droite".
```
