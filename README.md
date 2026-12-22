# Grow a Monster

**Grow a Monster** est un projet indépendant de jeu multijoueur Roblox développé par **MASHDEVFR**. Le jeu associe collection de créatures, progression, évolution, exploration et affrontements entre joueurs.

> **État du dépôt :** projet en développement. Cette page distingue les éléments décrits comme réalisés dans les documents du dépôt des fonctionnalités encore prévues. Elle ne constitue pas une garantie que chaque élément est actuellement présent dans la dernière sauvegarde Roblox Studio.

## Présentation

Le concept actif décrit dans le plan de développement est un jeu où les créatures du joueur restent dans sa base, sur des socles, et génèrent des revenus selon leur rareté. Le joueur développe sa collection, améliore sa base et prend part à des activités PvE et PvP.

La boucle de jeu envisagée est la suivante :

1. Développer sa base et sa collection de créatures.
2. Explorer la carte et rejoindre les zones d'activité.
3. Combattre des créatures et, selon les systèmes à venir, d'autres joueurs.
4. Obtenir des récompenses et faire progresser ses créatures.
5. Améliorer sa base et préparer les prochaines expéditions.

Le projet privilégie une progression lisible, des systèmes évolutifs et une conception qui peut être testée étape par étape.

## État du développement

Les documents de travail fournis avec ce dépôt décrivent notamment :

- un prototype initial d'éclosion d'œuf et d'évolution de créature ;
- une carte organisée autour de deux équipes, de bases et d'une zone de combat centrale ;
- des bases avec châteaux et emplacements de créatures ;
- des systèmes de frontières et d'avertissement de camp ennemi ;
- une ambiance sonore liée à la zone de combat ;
- des travaux de végétation, de biomes, de rivière, de ponts et de décor ;
- des expérimentations de HUD et d'interfaces ;
- une bibliothèque d'effets visuels classée par usage.

Le plan de développement conserve aussi des étapes non terminées ou à valider, notamment les grottes, les emplacements du marchand et du forgeron, plusieurs systèmes de déplacement, l'économie, la sauvegarde, le combat, les activités PvE, les boss et les systèmes de progression.

Consulte [`docs/ETAT_DU_PROJET.md`](docs/ETAT_DU_PROJET.md) pour le détail et les limites de cet état.

## Direction de conception actuellement documentée

Le plan actif de **Grow a Monster** décrit :

- deux équipes, rouge et bleue ;
- six bases par équipe, soit douze bases ;
- une carte de grande taille avec une zone de combat centrale ;
- des créatures installées dans la base plutôt que suivant le joueur ;
- des revenus générés au fil du temps selon la rareté ;
- une évolution des créatures depuis une interface ;
- des activités PvE, un boss événementiel, un marchand et un forgeron prévus dans la feuille de route ;
- un système de risque PvP et de prime encore prévu.

Les valeurs et décisions peuvent évoluer. Le plan de développement et le journal des décisions restent les références à consulter avant toute modification.

## Organisation des fichiers

Le dépôt contient principalement :

- des fichiers de places et de modèles Roblox Studio (`.rbxl`, `.rbxm`) ;
- des documents de conception et de suivi (`.md`, `.txt`) ;
- des références visuelles et techniques ;
- des ressources de démonstration, dont une vidéo.

Les scripts mentionnés dans certains journaux de travail ne sont pas nécessairement exportés individuellement dans ce dépôt. Les fichiers Roblox Studio peuvent contenir des éléments qui ne sont pas directement lisibles comme du code source dans l'interface GitHub.

## Documents utiles

- [`PLAN.md`](PLAN.md) — ordre de développement, éléments réalisés et tâches restantes.
- [`CLAUDE.md`](CLAUDE.md) — décisions de conception, règles de collaboration et historique du projet.
- [`TRAVAIL_ET_SAUVEGARDES.md`](TRAVAIL_ET_SAUVEGARDES.md) — organisation de travail et sauvegardes décrites dans le journal.
- [`VFX_BIBLIOTHEQUE.md`](VFX_BIBLIOTHEQUE.md) — inventaire et recommandations d'utilisation des effets visuels.
- [`VIRALWORKER.md`](VIRALWORKER.md) — demandes de création d'animations et consignes de travail.
- [`CAHIER_DES_CHARGES_DRAGONS.md`](CAHIER_DES_CHARGES_DRAGONS.md) — document de conception distinct, conservé comme référence et explicitement marqué comme **non appliqué**.

## Démarrer

1. Télécharger ou cloner le dépôt.
2. Ouvrir le fichier de place Roblox Studio correspondant à la version que vous souhaitez examiner.
3. Vérifier les notes de suivi avant de modifier la place.
4. Travailler sur une copie et conserver une sauvegarde avant toute modification.

Le dépôt ne fournit pas encore, dans son état actuel, un parcours d'installation automatisé ni une version publiée prête à rejoindre. Les étapes exactes peuvent dépendre de la place Roblox Studio utilisée.

## Contributions

Les retours structurés, rapports de bugs et propositions d'amélioration sont les bienvenus. Avant de proposer une modification, merci de consulter [`CONTRIBUTING.md`](CONTRIBUTING.md) et de préciser la version du fichier Roblox Studio concerné.

## Licence et ressources

Aucune licence open source globale n'est ajoutée à ce stade. Le dépôt contient des places Roblox, des modèles et des ressources dont les droits et conditions de redistribution doivent être vérifiés individuellement. **La mise à disposition publique du dépôt ne signifie pas que tous les assets peuvent être réutilisés, copiés ou redistribués.**

Voir [`docs/DROITS_ET_RESSOURCES.md`](docs/DROITS_ET_RESSOURCES.md) avant toute réutilisation.

## Transparence sur les chiffres

Aucun chiffre de téléchargements, d'utilisateurs actifs, de contributeurs externes ou de dépendances communautaires n'est revendiqué ici sans données vérifiables. Les indicateurs GitHub évoluent et doivent être consultés directement sur la page du dépôt.
