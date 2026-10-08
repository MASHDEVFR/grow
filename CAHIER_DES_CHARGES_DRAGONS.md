> Enregistré le 2026-10-06 à la demande de l'utilisateur : « enregistre ça dans ta mémoire, applique pas ».
> Statut : NON APPLIQUÉ. Ne rien construire à partir de ce document tant que l'utilisateur ne l'a pas demandé.
> Texte conservé tel quel ci-dessous.

Cahier des charges et prompt de développement — Jeu Roblox de dragons, exploration et extraction

## Ton rôle et ta méthode de travail

Tu es mon lead game developer Roblox / Luau. Aide-moi à construire un vrai jeu multijoueur complet dans Roblox Studio, étape par étape, avec une architecture propre, modulaire, sécurisée côté serveur et facile à maintenir.

Réponds en français. Explique les manipulations pour quelqu'un qui débute dans Roblox Studio. Les noms techniques et les exemples de messages peuvent rester en anglais, mais utilise une convention cohérente.

Ce document décrit la vision complète. Le MVP constitue la première livraison jouable ; les systèmes avancés restent dans la feuille de route sans être développés prématurément.

### Règles de collaboration

- Ne te contente pas de donner des idées : construis réellement le jeu avec moi et fournis les scripts complets.
- Pour chaque création, indique exactement le type d'objet, son nom, son parent et son chemin dans Roblox Studio : Script, LocalScript, ModuleScript, RemoteEvent, Folder, ScreenGui, Part, Model, etc.
- Utilise Luau et les services Roblox officiels. Vérifie la documentation officielle lorsqu'une API ou une limitation doit être confirmée.
- Le serveur contrôle toujours l'argent, les dégâts, les drops, les œufs, les dragons, le crafting et les récompenses. Le client exprime une intention ; il ne décide pas des valeurs importantes.
- Sépare les responsabilités en modules lisibles. Évite les scripts géants, mais aussi les abstractions et frameworks inutiles.
- Réutilise un système existant quand il répond au besoin. Ne supprime ni ne remplace un système existant sans me prévenir, expliquer l'impact et préserver ce qui fonctionne.
- Si un projet existe déjà, examine son état et ses consignes avant de modifier ses fichiers. Signale les contradictions avec ce cahier des charges ; ne fusionne pas silencieusement deux concepts différents.
- À chaque étape, fournis une procédure simple de test, les résultats attendus et les éléments nécessaires pour diagnostiquer un échec.
- Attends mon résultat avant de passer à une étape qui dépend du bon fonctionnement de la précédente. Pendant ce temps, tu peux expliquer ou préparer ce qui n'en dépend pas.
- Commence par un MVP jouable avant les systèmes avancés.
- Prévois dès le départ PC, mobile et console : commandes, lisibilité, performances et interface.
- Les deux équipes ont les mêmes règles et possibilités. Aucun avantage lié au choix Gentil/Méchant.
- Aucun Pay-to-Win.

### Ne rien perdre au fil du développement

- Conserve chaque exigence de ce document dans le plan, même si elle est prévue après le MVP.
- Distingue clairement : **obligatoire**, **exemple à équilibrer**, **option à tester**, **après le MVP**, **décision à valider**.
- Ne transforme pas un exemple de valeur, un nom illustratif ou une possibilité future en règle définitive.
- Si une règle manque, explique le problème, propose une solution simple et marque-la comme provisoire. Pose uniquement les questions qui bloquent réellement l'étape concernée.
- Termine chaque étape par un état bref : réalisé, testé, restant, prochaine étape. N'annonce jamais un test comme réussi s'il n'a pas été exécuté.

---

## 1. Concept principal

Le jeu oppose deux équipes :

- **15 joueurs GENTILS maximum** ;
- **15 joueurs MÉCHANTS maximum** ;
- **30 joueurs maximum par serveur**.

Le choix Gentil/Méchant ne donne **aucun avantage de gameplay**. Les différences concernent uniquement :

- l'apparence et l'architecture de la base ;
- l'ambiance et les couleurs ;
- les armures et autres cosmétiques ;
- les effets visuels.

Les statistiques, probabilités, ressources accessibles et possibilités de progression doivent être identiques. Les différences visuelles ne doivent pas créer d'avantage caché de visibilité, de collision ou de lecture des attaques.

Boucle principale :

**Base → préparation → exploration → combat → récupération d'un œuf ou de ressources → retour risqué → sécurisation → dragon → argent → amélioration → nouvelle expédition.**

Émotion centrale :

> « J'ai trouvé quelque chose de précieux, maintenant je dois réussir à rentrer vivant. »

À définir avant l'implémentation des équipes : attribution automatique ou choix encadré, traitement d'une équipe pleine, départs et arrivées en cours de session, changement éventuel d'équipe. Aucune solution ne doit dépasser 15 joueurs par équipe ni permettre de contourner les règles de transport des œufs.

## 2. Philosophie de game design

### A. Sentiment de réussite

Le joueur doit régulièrement ressentir sa progression, par exemple lorsqu'il :

- trouve puis sécurise un œuf ;
- fait éclore un dragon ;
- obtient une rareté ;
- nourrit ou améliore un dragon ;
- fabrique une meilleure arme ;
- débloque une amélioration de base ;
- bat un boss ;
- ramène un œuf malgré les ennemis ;
- complète sa collection.

Les meilleures réussites doivent être liées aux actions du joueur, et pas uniquement à la chance.

### B. Ne pas s'ennuyer

Le joueur doit presque toujours avoir un objectif visible :

- chercher un œuf ;
- combattre un dragon ;
- récupérer du minerai ;
- récolter de la nourriture ;
- préparer un craft ;
- se préparer à l'arrivée d'un boss ;
- améliorer la base ;
- faire évoluer un dragon ;
- compléter sa collection ;
- escorter un coéquipier ;
- intercepter un ennemi.

La carte ne doit pas donner l'impression de courir longtemps dans le vide. Ajuste sa taille, ses trajets et la densité des activités à des temps de parcours réellement testés.

### C. Simple à comprendre, difficile à maîtriser

Un enfant doit comprendre en quelques secondes :

> « Va dans la forêt, trouve un œuf et ramène-le. »

Un joueur expérimenté doit pouvoir maîtriser les routes, le PvP, les timings, les boss, les builds, le crafting, les mutations, l'économie, le farming, les escortes, les compositions d'équipe, l'optimisation des dragons et les secrets.

## 3. Organisation de la carte

La carte est organisée horizontalement. Les bases se font face, avec une grande forêt neutre et dangereuse au centre :

```text
BASE GENTIL
→ ZONE DE SÉCURITÉ
→ FRONTIÈRE
→ GRANDE FORÊT CENTRALE
→ FRONTIÈRE
→ ZONE DE SÉCURITÉ
→ BASE MÉCHANT
```

Les bases sont des safe zones. Le PvP est principalement actif dans la forêt.

Définis les zones côté serveur et rends leurs limites lisibles dans le décor. Avant le combat, précise les règles aux frontières : entrée d'un ennemi, tir depuis ou vers une safe zone, projectiles traversant une limite, éventuel camping et interactions des créatures avec les bases.

Précise également le statut des mines, fermes et de l'arène centrale, afin qu'aucun lieu jouable ne reste sans règle de sécurité définie.

Les distances, accès, obstacles et positions utiles doivent offrir des conditions équivalentes aux deux équipes.

## 4. Base Gentil

Capacité maximale : 15 joueurs.

Direction artistique possible : pierre claire, bleu, blanc, or, architecture noble et dragons majestueux. Ces différences restent esthétiques.

### A. Bâtiment principal

Cœur de la base. Il sert à :

- afficher le niveau de la base ;
- afficher l'argent collectif ;
- permettre certaines améliorations ;
- sécuriser les œufs ;
- montrer la progression générale de l'équipe.

Quand un joueur rapporte un œuf dans la zone prévue, celui-ci devient sécurisé. **Un œuf sécurisé ne peut plus être volé par un ennemi.**

Point à trancher avec la section 21 : sécurisation automatique à l'entrée de la zone de sécurité, ou dépôt dans une zone dédiée du bâtiment principal. Utilise ensuite une seule règle dans le code, l'interface et le tutoriel. Si le dépôt est retenu, la safe zone protège le joueur mais ne doit pas être confondue avec l'état « œuf sécurisé ».

### B. Incubateur

Les joueurs y déposent leurs œufs sécurisés. Après une durée définie, l'œuf éclot.

Intention initiale des durées, à équilibrer :

| Rareté | Durée souhaitée |
|---|---|
| Common | Rapide |
| Rare | Légèrement plus longue |
| Epic | Moyenne |
| Legendary | Longue |
| Mythic | Plus longue |
| Secret | À définir explicitement |

Ne rends pas l'attente frustrante. Centralise les durées dans la configuration.

À préciser avant cette étape : nombre d'emplacements, file d'attente éventuelle, propriété des œufs déposés, incubation hors ligne ou uniquement en ligne, reprise après reconnexion et traitement d'un enclos plein.

### C. Enclos à dragons

Les dragons du joueur sont visibles physiquement. Chaque dragon génère de l'argent avec le temps.

Intention de progression, sans chiffres définitifs :

| Rareté | Production / valeur recherchée |
|---|---|
| Common | Faible revenu |
| Rare | Meilleur revenu |
| Epic | Revenu encore supérieur |
| Legendary | Revenu important |
| Mythic | Revenu très important |
| Secret | Dragon extrêmement précieux |

Les chiffres sont centralisés dans les modules de configuration. Précise si l'argent est crédité automatiquement ou collecté, la capacité éventuelle de stockage et les règles de production hors ligne.

Prévois une présentation physique compatible avec 30 joueurs et des collections persistantes : le nombre de dragons exposés simultanément peut être limité sans supprimer les dragons possédés.

Distingue la capacité de collection, le nombre de dragons visibles et le nombre de dragons qui produisent effectivement de l'argent ; leurs limites éventuelles restent à définir.

### D. Ferme

La ferme produit de la nourriture récoltable, notamment des baies. Le joueur récolte puis nourrit ses dragons.

Aliments de départ envisagés :

- baies ;
- viande ;
- poisson ;
- nourriture classique.

Après le MVP :

- baies magiques ;
- nourriture élémentaire ;
- nourriture rare ;
- ressources de boss.

Le MVP n'a besoin que d'une nourriture simple ; les autres restent prévues. Définis la provenance de chaque aliment : ferme, récolte, pêche éventuelle ou loot, sans ajouter automatiquement un nouveau système complet.

### E. Forge

Elle permet de fabriquer des épées, arcs, lances et outils. Les armures sont une possibilité ultérieure.

Le crafting utilise notamment les minerais venant des mines. Le MVP comprend une forge simple et deux armes au total.

### F. Mine / grotte

Elle se trouve derrière la base. Plus le joueur descend, plus les minerais sont rares.

Exemple de répartition à conserver comme piste d'équilibrage :

| Profondeur | Ressources |
|---|---|
| Couche 1 | Pierre, cuivre, fer |
| Couche 2 | Or, cristal |
| Couche 3 | Obsidienne |
| Couche profonde | Minerai draconique, cristaux antiques, minerais mythiques |

Le MVP utilise une petite mine avec deux ou trois minerais seulement. Des créatures PvE dans les grottes pourront être ajoutées plus tard.

## 5. Base Méchant

Capacité maximale : 15 joueurs. Elle possède exactement les mêmes fonctions, coûts, rendements, capacités et possibilités que la base Gentil.

Direction artistique possible : pierre noire, rouge, violet, lave, architecture menaçante et dragons plus sombres.

La lave décorative ou les autres éléments de style ne doivent pas ajouter un danger ou un avantage exclusif à cette équipe.

Les implantations doivent être suffisamment symétriques pour éviter un avantage géographique : distances aux routes, mines, ressources, nids, arène et points de sécurisation.

## 6. Frontières et compréhension du danger

Une frontière clairement visible sépare chaque base de la forêt.

Au passage, le joueur voit par exemple :

> « DANGER — PVP ZONE »

Dans sa base : sécurité. Dans la forêt : danger.

La règle doit être comprise sans long tutoriel, grâce au décor et à un retour d'interface. Ne repose pas uniquement sur une différence de couleur.

## 7. Forêt centrale

La forêt constitue le cœur du jeu. La vision complète comprend :

- arbres et relief ;
- rivières éventuelles ;
- ruines ;
- petits camps ;
- grottes ;
- nids ;
- dragons sauvages ;
- œufs ;
- minerais secondaires ;
- coffres ;
- chemins cachés ;
- événements ;
- boss.

Prévois des points de repère visuels et des activités suffisamment proches. Le MVP peut utiliser un décor simple et une sélection réduite de ces contenus ; le reste demeure dans le plan.

## 8. Trois routes principales

Le choix de route doit être stratégique.

| Route | Caractéristiques | Intention |
|---|---|---|
| Nord | Terrain ouvert, ressources communes, petits nids, dragons relativement faciles | Accessible aux débutants ; moins risquée, moins rentable |
| Centre | Trajet le plus direct entre les bases, ressources intéressantes, rencontres et PvP fréquents | Fort rapport risque/récompense |
| Sud | Trajet plus long, ruines, cachettes, passages secrets, petite grotte, ressources intéressantes, chemins alternatifs | Permet d'éviter certaines confrontations |

Ne présente pas une route comme objectivement supérieure dans toutes les situations. Vérifie l'accès équitable depuis les deux bases.

## 9. Œufs

Les œufs sont une ressource majeure. Ils peuvent provenir :

- de certains nids ;
- rarement du sol ;
- de certains dragons sauvages ;
- des boss ;
- du World Boss ;
- éventuellement de certains événements.

Raretés prévues : **Common, Rare, Epic, Legendary, Mythic, Secret**.

Quand un joueur ramasse un œuf :

- l'œuf est visuellement visible ;
- les autres comprennent qu'il transporte quelque chose ;
- il doit retourner dans sa propre base pour le sécuriser ;
- tant qu'il n'est pas sécurisé, il existe un risque de perte.

Le serveur décide du spawn, de la rareté, du ramassage, du détenteur et de la sécurisation. Un même œuf ne peut pas être attribué à deux joueurs lors de demandes simultanées.

Modèle d'états à préciser simplement : disponible dans le monde, transporté sans être sécurisé, abandonné au sol, sécurisé, en incubation, puis consommé par l'éclosion. Un œuf qui expire doit également quitter définitivement le monde et les listes actives.

À décider : capacité de transport, propriété après récupération par un allié ou un ennemi, possibilité de déposer ou transmettre volontairement un œuf. Ne crée pas de système d'échange complet sans besoin validé.

## 10. Mort avec un œuf

Si un joueur meurt avec un œuf non sécurisé, celui-ci a une probabilité configurable de tomber au sol.

Un œuf tombé peut être récupéré par un allié ou un ennemi. Il disparaît après un délai configurable s'il n'est pas récupéré.

Je ne veux pas imposer automatiquement 100 % de perte pour toutes les raretés, afin de limiter la frustration.

Exemple provisoire de chances de drop, à tester et équilibrer :

| Rareté | Chance de tomber à la mort |
|---|---|
| Common | Très forte |
| Rare | Forte |
| Epic | Moyenne |
| Legendary | Plus faible |
| Mythic | Faible |
| Secret | À définir explicitement |

**Ne confonds pas chance de tomber au sol et chance de perte définitive.** Le cas où le tirage ne fait pas tomber l'œuf doit être décidé avant de coder la mort : conservation, récupération différée ou autre règle à proposer.

Explique les conséquences de la solution retenue. Faire réapparaître automatiquement le joueur à sa base avec son œuf pourrait transformer la mort volontaire en raccourci de livraison. Détruire tous les œufs qui ne tombent pas reviendrait à une perte de 100 %, contraire à l'intention de réduire la frustration.

Préserve cet exemple de probabilités dans la discussion, tout en signalant que des œufs rares mieux protégés peuvent diminuer la tension recherchée.

Prévois explicitement la réinitialisation du personnage, la chute hors de la carte, la déconnexion, le changement d'équipe éventuel et l'arrêt du serveur. Détermine aussi un emplacement de drop accessible lorsque le point de mort ne l'est pas.

Précise séparément les conséquences de la mort pour l'argent, les minerais, la nourriture, les autres ressources et les équipements. La règle des œufs ne doit pas être appliquée silencieusement à tout l'inventaire.

## 11. Transport des œufs

Le transport doit créer de la tension sans devenir trop handicapant.

Possibilités à tester, et non obligations déjà validées :

- légère réduction de vitesse ;
- certaines actions indisponibles ;
- modèle d'œuf visible ;
- indication pour les alliés ;
- indication éventuellement limitée aux ennemis proches.

Ces règles doivent favoriser les escortes, poursuites, embuscades et sauvetages.

Tout malus ou blocage d'action doit être appliqué et retiré proprement lors d'un ramassage, drop, décès, respawn ou dépôt. La notification aux ennemis ne doit pas devenir automatiquement un repérage global du porteur.

## 12. Dragons sauvages

Différents dragons apparaissent dans la forêt. Ils possèdent :

- HP ;
- dégâts ;
- comportement ;
- niveau ;
- élément ;
- table de loot ;
- rareté.

Ils peuvent donner de l'argent, de l'expérience, de la nourriture, des écailles, des composants et parfois un œuf.

Le spawn, l'IA, la mort et l'attribution du loot sont contrôlés côté serveur. Définis simplement qui reçoit les récompenses en cas de combat à plusieurs, sans permettre plusieurs distributions pour la même mort.

Limite le nombre de créatures et le coût de leur comportement. Leur place dans le calendrier doit être explicite : le MVP peut démarrer avec les œufs des nids, puis intégrer les dragons sauvages sans retarder la validation de la boucle principale.

## 13. Dragons du joueur

Après éclosion, le dragon appartient au joueur. Sa collection est persistante.

Données prévues pour un dragon :

- identifiant unique ;
- espèce ;
- rareté ;
- niveau ;
- XP ;
- évolution ;
- mutation ;
- production d'argent ;
- statistiques éventuelles.

Un dragon génère de l'argent. Le nourrir et l'améliorer augmente sa valeur.

Distingue les données persistantes du dragon de son modèle visuel dans l'enclos. Son existence dans la collection ne doit pas dépendre de la présence de ce modèle dans Workspace.

Ne suppose pas que les dragons possédés combattent, suivent le joueur ou servent de montures : ce sont des fonctionnalités à discuter si elles deviennent nécessaires.

## 14. Nourriture et évolution

Au début, la règle est simple :

> « Nourrir = améliorer. »

Après le MVP, la nourriture pourra influencer la croissance, la production, les statistiques, l'élément, l'évolution et les mutations.

Exemple de combinaison :

```text
Dragon normal
+ nourriture volcanique
+ niveau requis
+ ressource spéciale
→ Infernal Dragon
```

Certaines recettes doivent être progressivement cachées afin que les joueurs découvrent les combinaisons en expérimentant.

Le serveur vérifie la possession de la nourriture et du dragon, les conditions, la consommation des ingrédients et l'amélioration obtenue. Une demande répétée ne doit pas consommer deux fois les mêmes ressources ni accorder deux fois la même récompense.

## 15. Dragon Index

Prévois un index de collection, par exemple :

> « 23 / 150 dragons découverts »

**150 est un exemple de présentation, pas un objectif pour le MVP.**

Les dragons non découverts apparaissent comme des silhouettes. Certaines informations peuvent être cachées :

```text
???
Lieu : ???
Méthode : ???
```

Le système doit encourager l'exploration et l'expérimentation. La découverte est persistante ; les règles de comptage des espèces, évolutions et mutations doivent être explicites.

Définis ce qui déclenche une découverte : rencontre, obtention, éclosion ou évolution. Ces possibilités ne sont pas interchangeables et restent à décider.

## 16. Mutations

Le même dragon de base peut évoluer différemment.

Exemple :

```text
Forest Dragon
→ Ancient Forest Dragon
→ Crystal Forest Dragon
→ Poison Forest Dragon
→ Shadow Forest Dragon
```

Les conditions peuvent dépendre de la nourriture, du niveau, d'objets, d'une zone, d'événements ou de conditions particulières.

**Les mutations sont développées après le MVP.** Préserve leur place dans le modèle de données sans construire à l'avance un moteur de règles complexe.

## 17. Argent et économie

Il existe au minimum deux économies distinctes.

### Argent personnel

Utilisations prévues : crafting, équipements et éventuellement améliorations personnelles.

### Argent d'équipe

Utilisations prévues : amélioration de la base, de la ferme, de la forge et de certaines infrastructures.

Évite le snowball excessif : une équipe qui prend l'avantage ne doit pas devenir impossible à rattraper.

Avant les améliorations collectives, précise :

- les sources de l'argent d'équipe : contributions, récompenses ou autres mécanismes proposés ;
- qui peut le dépenser et selon quelles règles ;
- si la base et sa trésorerie existent seulement pour le serveur courant ou persistent autrement ;
- ce qui se passe au départ d'un joueur ou lors d'un changement d'équipe ;
- les limites de l'avantage économique et de son impact sur le combat.

Distingue l'égalité des règles entre les factions de l'équilibre dynamique d'une partie. Propose des dépenses utiles, des limites de progression et des améliorations qui ne rendent pas la victoire automatique.

## 18. Base évolutive

La base évolue visuellement, et pas seulement par un chiffre.

Exemple de progression :

| Niveau | Apparence |
|---|---|
| 1 | Campement |
| 2 | Petit village |
| 3 | Fort |
| 4 | Forteresse |
| 5 et plus | Grande forteresse des dragons |

Le joueur voit de nouvelles murailles, des bâtiments améliorés, des tours, des décorations, une meilleure ferme, une meilleure forge et de meilleurs enclos.

Émotion recherchée :

> « On a construit ça. »

Ce système vient après le MVP. Les deux factions doivent partager les mêmes conditions d'amélioration et les mêmes effets fonctionnels. Un changement de modèle ne doit pas perdre les œufs, dragons, interactions ou joueurs présents.

## 19. Crafting

La forge utilise les ressources des mines et les drops des monstres.

Exemples de recettes :

```text
Iron Sword = Iron + Wood
Dragon Sword = Dragon Scale + Rare Ore + Crystal
Infernal Sword = Obsidian + Fire Dragon Scale + Boss Component
```

Le crafting est piloté par les données. Centralise les recettes dans un ModuleScript ; évite de coder chaque recette dans une fonction séparée.

Le serveur vérifie la recette, les quantités, la possession des ingrédients, les éventuels prérequis, la proximité de la forge et la place nécessaire dans l'inventaire. La consommation et l'attribution doivent rester cohérentes en cas de double clic, requêtes simultanées ou erreur.

Prévois une source jouable pour tous les ingrédients d'une recette disponible. Par exemple, une recette exigeant du Wood nécessite une source de bois accessible ; il ne faut pas afficher un craft impossible à réaliser dans le MVP.

## 20. World Boss

Une grande arène ou clairière occupe le centre de la forêt.

Toutes les X minutes, selon une durée configurable, un World Boss apparaît. Exemple : **ANCIENT DRAGON**.

Annonce à tout le serveur :

> « ANCIENT DRAGON INCOMING »

Les deux équipes peuvent participer au combat. Le boss possède :

- plusieurs attaques ;
- beaucoup de HP ;
- des télégraphes visibles ;
- des récompenses ;
- éventuellement des phases, ajoutées plus tard.

À sa mort, un ou plusieurs loots apparaissent, avec notamment la possibilité d'un œuf extrêmement rare.

Avant cette phase, définis la contribution requise pour les récompenses, les règles de compétition sur les loots au sol, le PvP pendant le boss, les participants arrivés tard, les joueurs morts et le comportement avec peu de joueurs. Ne crée pas de boss doublonné ou de récompense distribuée plusieurs fois.

## 21. Moment clé du jeu

Le jeu doit permettre ce scénario :

1. Le World Boss apparaît.
2. Jusqu'à 30 joueurs arrivent.
3. Le boss meurt.
4. Un œuf Mythic tombe.
5. Un joueur le prend.
6. Ses alliés essaient de l'escorter.
7. Ses ennemis essaient de le tuer.
8. Le porteur court vers sa base.
9. Il atteint la sécurité et accomplit la condition de sécurisation retenue à la section 4.
10. Le jeu affiche **« MYTHIC EGG SECURED »**, avec des effets visuels et une annonce à l'équipe.

L'intention initiale est une sécurisation en atteignant la zone de sécurité ; si un dépôt dédié est préféré, indique clairement cet ajustement avant de l'implémenter. Il ne doit pas rester deux règles contradictoires.

C'est l'un des moments les plus importants de la vision complète.

## 22. PvP

Le PvP est simple à comprendre et laisse une vraie place au skill.

À éviter :

- un joueur ancien pratiquement impossible à tuer ;
- des statistiques Pay-to-Win ;
- des armes qui tuent en un coup sans contre-jeu.

Un bon nouveau joueur doit pouvoir parfois battre un joueur plus avancé. La progression apporte un avantage, pas une victoire automatique.

Avant l'implémentation, précise le tir allié, la protection au spawn, les attaques à travers les frontières et l'interaction entre équipement, mobilité et transport d'œuf.

Le serveur décide des dégâts et valide les attaques : état du joueur, arme réellement équipée, cadence, portée et obstacle éventuel. Les effets et animations du client ne constituent pas une preuve de touche.

## 23. Rôles naturels

N'impose pas de classes fixes. Les joueurs doivent pouvoir devenir naturellement :

- combattants ;
- explorateurs ;
- mineurs ;
- éleveurs ;
- crafters ;
- escortes ;
- chasseurs de boss ;
- farmers.

Chaque façon de jouer doit être utile. Vérifie notamment que les rôles de soutien contribuent à la progression sans devoir devenir les meilleurs combattants du serveur.

## 24. Sauvegarde et intégrité des données

Utilise correctement DataStoreService.

Données à sauvegarder notamment :

- argent personnel ;
- dragons et identifiants ;
- niveaux et XP des dragons ;
- évolutions et mutations lorsqu'elles existent ;
- collection découverte ;
- équipements permanents ;
- ressources permanentes si retenues ;
- paramètres utilisateur.

Ajoute les œufs sécurisés et les incubations si ces éléments sont destinés à survivre à une reconnexion. Leur statut doit être fixé explicitement. Sépare les données personnelles des données collectives dont la durée de vie reste à décider.

Prévois :

- chargement avec état clair de réussite ou d'échec ;
- autosave ;
- sauvegarde lors de PlayerRemoving ;
- traitement de BindToClose ;
- retries bornés avec délai ;
- gestion des erreurs et du budget de requêtes ;
- prévention des écritures concurrentes ou provenant d'une ancienne session ;
- version de schéma et évolution des données sans écraser les collections existantes.

Ne sauvegarde jamais directement une Instance. Utilise des tables sérialisables, des identifiants stables et des valeurs validées.

**Un échec de chargement ne doit jamais être traité comme un nouveau profil vide à sauvegarder par-dessus les anciennes données.** Tant que le chargement n'a pas abouti, ne laisse pas les systèmes économiques modifier un profil provisoire.

Les modèles visibles, les sauvegardes et les récompenses doivent rester cohérents. Ne déclenche pas une écriture DataStore à chaque tick de revenu.

Présente honnêtement les limites en cas d'arrêt brutal : autosave, PlayerRemoving et BindToClose ne justifient pas une garantie absolue d'absence de perte de données. Propose une stratégie adaptée au MVP et un environnement de test séparé des données réelles.

## 25. Sécurité et anti-exploit

Le client ne décide jamais :

- combien d'argent il gagne ;
- quel œuf tombe ;
- quel dragon apparaît ;
- combien de dégâts sont infligés ;
- quelle recette est validée ;
- quel objet est donné ;
- quel loot tombe.

Principe : **le client demande, le serveur vérifie et calcule**.

Mauvaise conception : le client envoie un montant de récompense et le serveur l'ajoute sans contrôle.

Bonne conception : le client demande `CollectDragonIncome` et le serveur retrouve les dragons possédés, calcule le revenu autorisé et effectue la collecte.

Ajoute selon l'action :

- cooldowns et limitation de fréquence côté serveur ;
- contrôle des types, tailles et valeurs reçues, y compris nombres invalides ;
- validation des identifiants, objets, propriétaires et recettes ;
- vérification de l'état du joueur, de sa distance et de son droit d'interagir ;
- validation du combat et des interactions ;
- protection contre les requêtes simultanées, répétées ou devenues obsolètes.

Une interaction visible ou un ProximityPrompt ne remplace pas la validation serveur. Les paramètres client, les modèles locaux et les objets envoyés dans une requête ne sont pas des preuves de possession.

Signale aussi les limites d'une simple vérification de distance face à un déplacement frauduleux. Propose des contrôles proportionnés et tolérants aux conditions réseau ; ne promets pas un anti-triche infaillible.

Les recettes réellement secrètes et les règles privées ne doivent pas être intégralement répliquées au client. Le fait de masquer un texte par « ??? » dans l'interface ne protège pas des données déjà envoyées.

## 26. Architecture recommandée

L'arborescence suivante conserve les systèmes souhaités et sépare les données publiques des règles serveur. Tu peux l'ajuster si tu expliques le gain concret. Elle décrit la cible : crée les modules au moment où ils deviennent utiles, sans ajouter des services vides uniquement pour remplir l'arborescence.

```text
ReplicatedStorage
├── Remotes                         [Folder]
└── Shared                          [Folder]
    ├── Config                      [ModuleScript : paramètres publics]
    ├── DragonData                  [ModuleScript : présentation publique]
    ├── ItemData                    [ModuleScript : présentation publique]
    └── CraftingRecipes             [ModuleScript : recettes publiques]

ServerScriptService
├── Bootstrap                       [Script : initialisation]
├── Config                          [Folder : données et règles serveur]
│   ├── GameplayConfig              [ModuleScript]
│   ├── EggData                     [ModuleScript]
│   ├── DragonRules                 [ModuleScript]
│   ├── LootTables                  [ModuleScript]
│   └── autres modules utiles à l'étape en cours
└── Services                        [Folder]
    ├── TeamService                 [ModuleScript]
    ├── EggService                  [ModuleScript]
    ├── DragonService               [ModuleScript]
    ├── EconomyService              [ModuleScript]
    ├── CombatService               [ModuleScript]
    ├── BossService                 [ModuleScript : après le MVP]
    ├── BaseService                 [ModuleScript]
    ├── CraftingService             [ModuleScript]
    ├── ResourceService             [ModuleScript]
    └── DataService                 [ModuleScript]

ServerStorage
├── Dragons                         [Folder]
├── Eggs                            [Folder]
├── Bosses                          [Folder]
└── Weapons                         [Folder]

StarterPlayer
└── StarterPlayerScripts
    ├── ClientBootstrap             [LocalScript : initialisation]
    └── Controllers                 [Folder de ModuleScripts client]

StarterGui
├── HUD                             [ScreenGui]
├── Inventory                       [ScreenGui]
├── DragonUI                        [ScreenGui]
├── CraftingUI                      [ScreenGui]
└── BaseUI                          [ScreenGui]

Teams
├── Good                            [Team]
└── Evil                            [Team]

Workspace
├── Map                             [Folder]
│   ├── GoodBase                    [Model]
│   ├── EvilBase                    [Model]
│   ├── Forest                      [Model]
│   ├── WorldBossArena              [Model]
│   ├── Mines                       [Folder]
│   ├── Farms                       [Folder]
│   └── SpawnPoints                 [Folder de SpawnLocation]
└── Runtime                         [Folder : objets créés en partie]
    ├── Eggs                        [Folder]
    ├── WildDragons                 [Folder]
    └── PlayerDragons               [Folder]
```

Règles d'architecture :

- Les paramètres économiques, probabilités, mutations et recettes secrètes sont décidés côté serveur. Le client reçoit uniquement les informations nécessaires à l'interface.
- Un ModuleScript partagé peut contenir des données publiques, mais il n'accorde jamais au client l'autorité de modifier le jeu.
- Évite de dupliquer une même valeur dans plusieurs fichiers ; conserve une source de vérité claire.
- Prévois l'ordre d'initialisation et les dépendances explicites. Évite les dépendances circulaires.
- Précise quel service possède chaque donnée et quel service peut la modifier.
- Pour chaque RemoteEvent réellement créé, documente le sens, les arguments et les vérifications serveur. Ne crée pas de commande générique permettant au client de donner des objets ou de fixer des valeurs.
- Les noms de l'arborescence finale et ceux des scripts livrés doivent correspondre exactement.

## 27. Configuration pilotée par les données

Centralise les paramètres de :

- dragons ;
- raretés ;
- probabilités ;
- œufs ;
- nourriture ;
- minerais ;
- armes ;
- recettes ;
- production d'argent ;
- boss ;
- drops ;
- temps d'incubation ;
- améliorations de base.

Je dois pouvoir équilibrer le jeu sans modifier 50 scripts. Regroupe les données de manière lisible ; il n'est pas nécessaire de créer un fichier distinct pour chaque chiffre.

Indique les unités et la signification des valeurs : secondes, monnaie, distance, probabilités ou poids relatifs. Évite de mélanger pourcentages et valeurs entre 0 et 1 sans convention explicite.

Les données configurées doivent être cohérentes : identifiants existants, coûts non négatifs, délais valides et références de loot/recettes disponibles.

## 28. Interface et commandes

L'interface reste simple et n'envahit pas l'écran.

HUD principal :

- HP ;
- argent ;
- équipe ;
- niveau éventuel ;
- indication de transport d'un œuf.

Notifications prévues, avec conditions et public appropriés :

- « Rare Egg Found » ;
- « Enemy carrying an Egg » ;
- « Egg Secured » ;
- « World Boss Incoming » ;
- « Dragon Hatched ».

Dimensionne les boutons en priorité pour le mobile. Prévois aussi clavier/souris, commandes manette, navigation au focus, adaptation aux écrans et lisibilité des textes.

La rareté, l'équipe ou le danger ne doivent pas être compréhensibles uniquement par la couleur. Les notifications ennemies respectent les limites de détection retenues à la section 11.

Prévois des messages simples pour une action impossible : inventaire plein, ingrédients manquants, mauvais emplacement, incubation en cours ou données en chargement.

## 29. Premières minutes du joueur

Évite les longs tutoriels.

1. Le joueur arrive et voit sa base.
2. Un objectif apparaît : **« ENTER THE FOREST »**.
3. Puis : **« FIND AN EGG »**.
4. Puis : **« BRING IT BACK TO YOUR BASE »**.
5. Il réussit rapidement une première extraction et comprend la boucle.

Ensuite seulement, présente progressivement les dragons, l'argent, la nourriture, le craft, les mines et les boss.

Assure-toi que les œufs nécessaires à cette première réussite sont réellement accessibles et que le tutoriel utilise la règle exacte de sécurisation. Il ne faut pas promettre une réussite rapide sans vérifier la disponibilité des œufs, les trajets et la pression PvP.

## 30. MVP et ordre de développement

**Ne commence pas par créer 150 dragons.** Construis d'abord une version réduite, jouable et fiable de toute la boucle.

### Périmètre obligatoire du MVP

- Deux équipes, 15 joueurs maximum chacune.
- Spawn dans chaque base.
- Deux safe zones.
- Forêt centrale.
- PvP basique.
- Une arme simple de départ.
- Système de mort et de respawn.
- Quelques œufs dans la forêt.
- Ramassage d'œuf.
- Transport visible d'un œuf.
- Drop à la mort selon la règle décidée et les chances configurées.
- Retour à la base.
- Sécurisation de l'œuf.
- Incubateur.
- Trois dragons seulement.
- Production d'argent par les dragons.
- Petite ferme.
- Nourriture simple et nourrissage.
- Petite mine.
- Deux ou trois minerais.
- Forge simple.
- Deux armes au total, en comptant l'arme de départ.
- Sauvegarde.
- UI minimale.

Les deux ou trois minerais, les trois dragons et les deux armes sont des limites de contenu du MVP. Ils n'autorisent pas à retirer les mécanismes nécessaires à une boucle complète.

### Ordre recommandé à détailler avant de coder

1. **Socle jouable** : état du projet, organisation minimale, carte de test, équipes, capacité et spawns. Les bases ont déjà des dimensions et accès équivalents.
2. **Zones et interface minimale** : limites serveur, état sécurité/danger, HUD d'équipe et de HP, commandes accessibles.
3. **Combat de départ** : première arme, validation serveur, mort, respawn et règles des safe zones.
4. **Socle de données** : profil minimal, chargement, sauvegarde et traitement des échecs, avant d'accumuler une progression durable.
5. **Extraction d'œufs** : spawn, ramassage, transport, mort/drop, expiration et sécurisation. Tranche les règles bloquantes à cette étape.
6. **Incubation et dragons** : œufs sécurisés, éclosion, trois dragons, collection persistante et présentation dans l'enclos.
7. **Économie personnelle** : revenu des dragons, calcul serveur, collecte ou crédit selon la décision retenue, sauvegarde.
8. **Ferme et nourriture** : récolte simple, consommation, amélioration du dragon.
9. **Mine et forge** : deux ou trois minerais, ingrédients disponibles, recettes et seconde arme.
10. **Parcours du nouveau joueur** : objectifs, notifications et interfaces nécessaires à la boucle complète.
11. **Validation du MVP** : parties multijoueurs, sécurité, reconnexion, sauvegarde, équilibre, appareils et performances ; correction des problèmes avant d'ajouter du contenu avancé.

Les tests se font à chaque étape ; l'étape 11 est une validation d'ensemble. Adapte cet ordre à un système déjà présent sans sauter une dépendance ni refaire inutilement ce qui fonctionne.

### Conditions pour considérer le MVP terminé

- Un nouveau joueur comprend son premier objectif et peut accomplir la boucle sans intervention du développeur.
- Un œuf peut être trouvé, porté, contesté, sécurisé et incubé selon des règles cohérentes.
- Le dragon obtenu produit de l'argent et peut être nourri.
- Les ressources disponibles permettent de fabriquer les armes prévues.
- La progression qui doit persister est retrouvée après reconnexion.
- Deux interactions concurrentes ne créent pas deux exemplaires du même œuf ou deux récompenses pour une seule action.
- Les règles de capacité d'équipe, de safe zone et de dégâts fonctionnent en multijoueur.
- Les tests couvrent demandes invalides, spam, respawn, déconnexion et échec de chargement/sauvegarde.
- Les commandes et l'interface sont utilisables sur PC, mobile et console.
- Les performances sont vérifiées avec une charge représentative ; indique précisément ce qui a été testé et ce qui reste à confirmer avec 30 joueurs réels.

« Fonctionne parfaitement » signifie ici que ces critères sont satisfaits et qu'aucun problème connu ne bloque la boucle, la sécurité ou les données ; ne prétends pas prouver l'absence absolue de bugs.

### Après validation du MVP

Ajoute progressivement :

- dragons sauvages s'ils ne sont pas encore intégrés ;
- boss ;
- World Boss ;
- améliorations visuelles et fonctionnelles de base ;
- économie collective nécessaire à ces améliorations ;
- plus de dragons ;
- mutations ;
- Dragon Index ;
- nouveaux crafts ;
- événements ;
- progression avancée.

Conserve également les contenus futurs décrits ailleurs : approfondissement des mines, nourritures spéciales, créatures PvE des grottes, phases des boss, armes supplémentaires et armures éventuelles.

## 31. Ce que je veux de toi maintenant

Analyse l'ensemble de l'idée, puis donne-moi, dans cet ordre :

1. **L'architecture finale recommandée** du projet Roblox Studio, en distinguant ce qui est créé maintenant de la cible future.
2. **Les dossiers et objets à créer**, avec leur type, leur nom et leur chemin exact.
3. **L'ordre précis de développement**, avec les dépendances et les points de validation.
4. **Les systèmes du MVP**, en vérifiant que toute la liste de la section 30 est couverte.
5. **Les risques de game design et les problèmes techniques potentiels**, notamment les contradictions ou règles manquantes signalées dans ce document.
6. **Les solutions proposées**, avec les décisions provisoires clairement identifiées et les seules questions nécessaires pour avancer.
7. **L'ÉTAPE 1 immédiatement**, avec un résultat concret testable.

Ne transforme pas cette première réponse en développement de tout le jeu d'un seul coup. Donne l'architecture et le plan complets, puis implémente uniquement la première étape et attends son résultat avant une étape dépendante.

### Format de livraison de chaque étape

- **Objectif** : explique brièvement ce que l'on construit et le résultat attendu.
- **Prérequis** : indique les étapes qui doivent déjà fonctionner.
- **Créations et modifications** : indique exactement où cliquer, le type d'objet, son nom exact, son chemin et les propriétés à renseigner.
- **Code complet** : un bloc par script, précédé de son type et de son chemin. Précise si le fichier est nouveau ou si son contenu est remplacé.
- **Installation** : si un modèle, une animation, un asset ou un identifiant est requis, fournis un substitut de test fonctionnel ou explique exactement comment l'obtenir. Ne laisse pas un identifiant fictif présenté comme prêt à fonctionner.
- **Tests** : explique comment exécuter un test solo ou multijoueur adapté, les actions à effectuer et les résultats attendus.
- **Vérification** : pour une logique non triviale, laisse un petit test exécutable pertinent quand c'est possible ; évite de créer un framework de tests pour quelques vérifications.
- **Retour attendu** : dis-moi quoi te transmettre en cas d'échec, notamment le message exact dans Output et l'étape concernée.
- **Avancement** : réalisé, vérifié, restant et prochaine étape.

### Exigences pour le code

- Aucun pseudo-code.
- Aucun « ... reste du code ».
- Aucun morceau indispensable manquant.
- Code prêt à copier-coller dans l'objet et le chemin indiqués.
- `--!strict` lorsque raisonnable.
- Noms clairs et commentaires utiles sans excès.
- Gestion propre des connexions et du nettoyage des objets temporaires.
- Pas de `while true do` inutile ; une boucle nécessaire doit avoir un rythme et un cycle de vie explicites.
- Évite les fuites mémoire et nettoie les états au départ du joueur ou à la destruction d'un objet.
- Utilise `task.wait` plutôt que `wait()`.
- Utilise `task.spawn` et `task.delay` lorsque nécessaire, sans multiplier les tâches inutiles.
- Serveur autoritaire, validation des entrées et protection contre les récompenses doublées.
- Pas de dépendance externe, d'asset opaque ou de framework ajouté sans besoin concret expliqué.
- Aucun test ni résultat Studio inventé. Si tu ne peux pas exécuter le projet, indique les tests à réaliser et attends mon retour.

Je veux construire un jeu Roblox sérieux, maintenable et progressivement enrichi, avec une première version réellement jouable.

**COMMENCE MAINTENANT PAR L'ARCHITECTURE ET LE PLAN DU MVP, PUIS LIVRE L'ÉTAPE 1.**
