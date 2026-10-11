# Pour Codex : ranger les nouveaux VFX + 9 scripts à mettre à jour dans Grow a Monster

Préparé par Claude (session cloud, sans accès à Roblox Studio). **Ce fichier remplace tout ancien `POUR_CODEX.md`.**
**Place de travail : `D:\GROW A MONSTER\GrowMonsterV2 (2).rbxl`** (celle ouverte dans Studio au 11/10) : travaille dedans.
Commence par une sauvegarde de la place dans `D:\GROW A MONSTER\backups\` (comme d'habitude).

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

- `StarterPack.EpeeTest.CombatInput` (LocalScript) : le geste part tout de suite (prédiction) ; petit pas en avant à chaque coup ; le bond d'esquive est joué ici
- `StarterPlayer.StarterPlayerScripts.WeaponAnimations` (LocalScript) : traînée blanche façon vidéo ; chaque geste part de la pose actuelle ; coups moins amortis ; joue la prédiction ; arc naturel sans viser
- `ReplicatedStorage.ServantAnimations` (ModuleScript) : coups secs (frappe qui part d'un coup) ; strikeWindow() ; predict() retient le dernier geste serveur
- `StarterPack.EpeeTest.EpeeCombatServer` (Script) : tampon de clic 0,15 s, garde tenue relevée à la fin du geste, plus de bond côté serveur
- `ServerScriptService.GrowCombat` (ModuleScript) : StunEndT (heure serveur) ; posture récupérée pour tous ; commentaires corrigés
- `StarterPack.Arc.BowServer` (Script) : flèches via Combat.damageTarget (pas de tir allié, pas de dégâts dans les camps) ; flèche nettoyée
- `StarterPlayer.StarterPlayerScripts.BodyMotion` (LocalScript) : retour en douceur en sortant une arme ; s'adapte à l'apparence de l'avatar
- `StarterPlayer.StarterPlayerScripts.CameraLock` (LocalScript) : ne force plus AutoRotate à chaque image (tremblement en visant à l'arc)
- `ServerScriptService.R15Characters` (Script) : animations de l'avatar mises à 0 (gardent AnimationDefaults) ; apparence lue une fois

Pourquoi en bref : le joueur attendait l'aller-retour réseau avant de voir son coup ; l'esquive partait en retard ;
des clics étaient perdus ; les flèches ignoraient les règles du combat ; CameraLock et l'arc se battaient pour
`AutoRotate` ; BodyMotion faisait un à-coup en sortant une arme. Animations (choix de l'utilisateur d'après la vidéo) :
traînée blanche, petit pas en avant, coups secs. Rythme des combos et dégâts inchangés ; le serveur reste seul juge
des dégâts. Le client lit le nouvel attribut `StunEndT` (heure serveur) pour ne pas prédire un geste pendant un étourdissement.


---

## 1. `StarterPack.EpeeTest.CombatInput` (LocalScript)

Le geste part tout de suite (prédiction) ; petit pas en avant à chaque coup ; le bond d'esquive est joué ici.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -3,6 +3,84 @@ local CAS=game:GetService("ContextActionService")
 local UIS=game:GetService("UserInputService")
 local Players=game:GetService("Players")
+local Anim=require(game.ReplicatedStorage:WaitForChild("ServantAnimations"))
 local Request=Tool:WaitForChild("CombatRequest")
-local function blockOff()Request:FireServer("Block",false)end
+-- Prédiction : le joueur voit son propre geste tout de suite, sans attendre l'aller-retour réseau.
+-- Même calendrier que EpeeCombatServer, qui reste seul juge des dégâts ; WeaponAnimations joue la prédiction.
+local BUFFER=.15
+local DASH_TIME,DASH_SPEED=.18,75
+-- Petit pas en avant pendant la frappe (vidéo « Sword Combat 2 ») : { durée (s), vitesse (studs/s) }
+local LUNGE={M1_1={.12,20},M1_2={.12,20},M1_3={.12,20},M1_4={.14,30},Lourd={.16,34}}
+local nextAttack,lastAttack,combo=0,-math.huge,0
+local nextDash,nextCounter=0,0
+local queued=false
+local holdingBlock=false
+local function blockOff()holdingBlock=false;Request:FireServer("Block",false)end
+local function ready(c)
+ local h=c and c:FindFirstChildOfClass("Humanoid")
+ return Tool.Parent==c and h and h.Health>0 and (c:GetAttribute("StunEndT")or 0)<=workspace:GetServerTimeNow()
+end
+local function dashName(root,dir)
+ local f,r=dir:Dot(root.CFrame.LookVector),dir:Dot(root.CFrame.RightVector)
+ return "Esq_"..(math.abs(f)>=math.abs(r)and(f>=0 and "Avant"or"Arriere")or(r>=0 and"Droite"or"Gauche"))
+end
+-- Pousse son propre personnage (le client possède sa physique, donc sans délai), en s'arrêtant
+-- `margin` studs avant un mur ou un autre personnage ; buissons et volumes invisibles ne comptent pas.
+local function push(c,root,dir,speed,duration,margin)
+ local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
+ params.FilterDescendantsInstances={c};params.RespectCanCollide=true
+ local wall=workspace:Raycast(root.Position,dir*(speed*duration+margin),params)
+ if wall then speed=math.max(0,(wall.Distance-margin)/duration)end
+ if speed<=0 then return end
+ local attachment=Instance.new("Attachment");attachment.Parent=root
+ local velocity=Instance.new("LinearVelocity");velocity.Attachment0=attachment
+ velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
+ velocity.PrimaryTangentAxis=Vector3.xAxis;velocity.SecondaryTangentAxis=Vector3.zAxis
+ velocity.PlaneVelocity=Vector2.new(dir.X,dir.Z)*speed;velocity.MaxForce=100000;velocity.Parent=root
+ task.delay(duration,function()
+  velocity:Destroy();attachment:Destroy()
+  if root.Parent then local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)end
+ end)
+end
+local function lunge(c,act)
+ local s0=Anim.strikeWindow(act);local step=LUNGE[act];local guess=Anim.predicted[c]
+ if not s0 or not step then return end
+ task.delay(s0,function()
+  -- seulement si le geste a bien lieu (pas remplacé par un coup reçu) et les pieds au sol
+  local root=c:FindFirstChild("HumanoidRootPart");local h=c:FindFirstChildOfClass("Humanoid")
+  if Anim.predicted[c]~=guess or not ready(c)or not root or root.Anchored or not h or h.FloorMaterial==Enum.Material.Air then return end
+  local look=root.CFrame.LookVector;local dir=Vector3.new(look.X,0,look.Z)
+  if dir.Magnitude>.01 then push(c,root,dir.Unit,step[2],step[1],2.5)end
+ end)
+end
+local function predictAttack(heavy)
+ local c=Players.LocalPlayer.Character;local now=os.clock()
+ if not ready(c)or holdingBlock or c:GetAttribute("Blocking")then return end
+ if now<nextAttack then
+  if not queued and nextAttack-now<=BUFFER then
+   queued=true
+   task.delay(nextAttack-now,function()queued=false;predictAttack(heavy)end)
+  end
+  return
+ end
+ combo=heavy and 0 or(now-lastAttack<1.3 and combo%4+1 or 1);lastAttack=now
+ local act=heavy and "Lourd"or "M1_"..combo
+ nextAttack=now+Anim.CLIPS[act].length
+ Anim.predict(c,act)
+ lunge(c,act)
+end
+local function predictCounter(c)
+ local now=os.clock()
+ if not ready(c)or now<nextCounter or now<nextAttack then return end
+ nextCounter=now+2;nextAttack=now+.7
+ Anim.predict(c,"Contre")
+end
+-- Le bond est joué ici : le client possède la physique de son personnage, il part donc sans délai
+local function dash(c,root,dir)
+ local now=os.clock()
+ if not ready(c)or now<nextDash or root.Anchored then return end
+ nextDash=now+1.2;nextAttack=math.max(nextAttack,now+.32)
+ Anim.predict(c,dashName(root,dir))
+ push(c,root,dir,DASH_SPEED,DASH_TIME,2)
+end
 local function action(name,state)
  if state~=Enum.UserInputState.Begin then
@@ -13,10 +91,14 @@ local function action(name,state)
  local root=c and c:FindFirstChild("HumanoidRootPart")
  if not root then return Enum.ContextActionResult.Pass end
- if name=="GrowBlock"then Request:FireServer("Block",true)
+ if name=="GrowBlock"then holdingBlock=true;Request:FireServer("Block",true)
  elseif name=="GrowDash"then
   local dir=c.Humanoid.MoveDirection
   if dir.Magnitude<.1 then dir=-root.CFrame.LookVector end
-  Request:FireServer("Dash",dir)
- else Request:FireServer(name=="GrowHeavy"and"Heavy"or"Counter")end
+  dir=Vector3.new(dir.X,0,dir.Z)
+  if dir.Magnitude<.01 then return Enum.ContextActionResult.Sink end
+  dir=dir.Unit
+  Request:FireServer("Dash",dir);dash(c,root,dir)
+ elseif name=="GrowHeavy"then Request:FireServer("Heavy");predictAttack(true)
+ else Request:FireServer("Counter");predictCounter(c)end
  return Enum.ContextActionResult.Sink
 end
@@ -27,4 +109,5 @@ local bindings={
  {"GrowDash","Esquive",Enum.KeyCode.Q,Enum.KeyCode.ButtonR1},
 }
+Tool.Activated:Connect(function()predictAttack(false)end)
 Tool.Equipped:Connect(function()
  for i,b in bindings do
@@ -35,4 +118,5 @@ end)
 local function cleanup()
  blockOff();for _,b in bindings do CAS:UnbindAction(b[1])end
+ local c=Players.LocalPlayer.Character;if c then Anim.predicted[c]=nil end
 end
 Tool.Unequipped:Connect(cleanup)
```

### Nouveau code complet

```lua
local Tool=script.Parent
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local Anim=require(game.ReplicatedStorage:WaitForChild("ServantAnimations"))
local Request=Tool:WaitForChild("CombatRequest")
-- Prédiction : le joueur voit son propre geste tout de suite, sans attendre l'aller-retour réseau.
-- Même calendrier que EpeeCombatServer, qui reste seul juge des dégâts ; WeaponAnimations joue la prédiction.
local BUFFER=.15
local DASH_TIME,DASH_SPEED=.18,75
-- Petit pas en avant pendant la frappe (vidéo « Sword Combat 2 ») : { durée (s), vitesse (studs/s) }
local LUNGE={M1_1={.12,20},M1_2={.12,20},M1_3={.12,20},M1_4={.14,30},Lourd={.16,34}}
local nextAttack,lastAttack,combo=0,-math.huge,0
local nextDash,nextCounter=0,0
local queued=false
local holdingBlock=false
local function blockOff()holdingBlock=false;Request:FireServer("Block",false)end
local function ready(c)
 local h=c and c:FindFirstChildOfClass("Humanoid")
 return Tool.Parent==c and h and h.Health>0 and (c:GetAttribute("StunEndT")or 0)<=workspace:GetServerTimeNow()
end
local function dashName(root,dir)
 local f,r=dir:Dot(root.CFrame.LookVector),dir:Dot(root.CFrame.RightVector)
 return "Esq_"..(math.abs(f)>=math.abs(r)and(f>=0 and "Avant"or"Arriere")or(r>=0 and"Droite"or"Gauche"))
end
-- Pousse son propre personnage (le client possède sa physique, donc sans délai), en s'arrêtant
-- `margin` studs avant un mur ou un autre personnage ; buissons et volumes invisibles ne comptent pas.
local function push(c,root,dir,speed,duration,margin)
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={c};params.RespectCanCollide=true
 local wall=workspace:Raycast(root.Position,dir*(speed*duration+margin),params)
 if wall then speed=math.max(0,(wall.Distance-margin)/duration)end
 if speed<=0 then return end
 local attachment=Instance.new("Attachment");attachment.Parent=root
 local velocity=Instance.new("LinearVelocity");velocity.Attachment0=attachment
 velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
 velocity.PrimaryTangentAxis=Vector3.xAxis;velocity.SecondaryTangentAxis=Vector3.zAxis
 velocity.PlaneVelocity=Vector2.new(dir.X,dir.Z)*speed;velocity.MaxForce=100000;velocity.Parent=root
 task.delay(duration,function()
  velocity:Destroy();attachment:Destroy()
  if root.Parent then local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)end
 end)
end
local function lunge(c,act)
 local s0=Anim.strikeWindow(act);local step=LUNGE[act];local guess=Anim.predicted[c]
 if not s0 or not step then return end
 task.delay(s0,function()
  -- seulement si le geste a bien lieu (pas remplacé par un coup reçu) et les pieds au sol
  local root=c:FindFirstChild("HumanoidRootPart");local h=c:FindFirstChildOfClass("Humanoid")
  if Anim.predicted[c]~=guess or not ready(c)or not root or root.Anchored or not h or h.FloorMaterial==Enum.Material.Air then return end
  local look=root.CFrame.LookVector;local dir=Vector3.new(look.X,0,look.Z)
  if dir.Magnitude>.01 then push(c,root,dir.Unit,step[2],step[1],2.5)end
 end)
end
local function predictAttack(heavy)
 local c=Players.LocalPlayer.Character;local now=os.clock()
 if not ready(c)or holdingBlock or c:GetAttribute("Blocking")then return end
 if now<nextAttack then
  if not queued and nextAttack-now<=BUFFER then
   queued=true
   task.delay(nextAttack-now,function()queued=false;predictAttack(heavy)end)
  end
  return
 end
 combo=heavy and 0 or(now-lastAttack<1.3 and combo%4+1 or 1);lastAttack=now
 local act=heavy and "Lourd"or "M1_"..combo
 nextAttack=now+Anim.CLIPS[act].length
 Anim.predict(c,act)
 lunge(c,act)
end
local function predictCounter(c)
 local now=os.clock()
 if not ready(c)or now<nextCounter or now<nextAttack then return end
 nextCounter=now+2;nextAttack=now+.7
 Anim.predict(c,"Contre")
end
-- Le bond est joué ici : le client possède la physique de son personnage, il part donc sans délai
local function dash(c,root,dir)
 local now=os.clock()
 if not ready(c)or now<nextDash or root.Anchored then return end
 nextDash=now+1.2;nextAttack=math.max(nextAttack,now+.32)
 Anim.predict(c,dashName(root,dir))
 push(c,root,dir,DASH_SPEED,DASH_TIME,2)
end
local function action(name,state)
 if state~=Enum.UserInputState.Begin then
  if name=="GrowBlock"then blockOff()end
  return Enum.ContextActionResult.Sink
 end
 local c=Players.LocalPlayer.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root then return Enum.ContextActionResult.Pass end
 if name=="GrowBlock"then holdingBlock=true;Request:FireServer("Block",true)
 elseif name=="GrowDash"then
  local dir=c.Humanoid.MoveDirection
  if dir.Magnitude<.1 then dir=-root.CFrame.LookVector end
  dir=Vector3.new(dir.X,0,dir.Z)
  if dir.Magnitude<.01 then return Enum.ContextActionResult.Sink end
  dir=dir.Unit
  Request:FireServer("Dash",dir);dash(c,root,dir)
 elseif name=="GrowHeavy"then Request:FireServer("Heavy");predictAttack(true)
 else Request:FireServer("Counter");predictCounter(c)end
 return Enum.ContextActionResult.Sink
end
local bindings={
 {"GrowBlock","Garde",Enum.UserInputType.MouseButton2,Enum.KeyCode.ButtonL2},
 {"GrowHeavy","Lourd",Enum.KeyCode.T,Enum.KeyCode.ButtonY},
 {"GrowCounter","Contre",Enum.KeyCode.F,Enum.KeyCode.ButtonB},
 {"GrowDash","Esquive",Enum.KeyCode.Q,Enum.KeyCode.ButtonR1},
}
Tool.Activated:Connect(function()predictAttack(false)end)
Tool.Equipped:Connect(function()
 for i,b in bindings do
  CAS:BindAction(b[1],action,true,b[3],b[4]);CAS:SetTitle(b[1],b[2])
  CAS:SetPosition(b[1],UDim2.new(1,-80-(i-1)%2*85,1,-190-math.floor((i-1)/2)*70))
 end
end)
local function cleanup()
 blockOff();for _,b in bindings do CAS:UnbindAction(b[1])end
 local c=Players.LocalPlayer.Character;if c then Anim.predicted[c]=nil end
end
Tool.Unequipped:Connect(cleanup)
UIS.WindowFocusReleased:Connect(blockOff)
Tool.Destroying:Connect(cleanup)
```


---

## 2. `StarterPlayer.StarterPlayerScripts.WeaponAnimations` (LocalScript)

Traînée blanche façon vidéo ; chaque geste part de la pose actuelle ; coups moins amortis ; joue la prédiction ; arc naturel sans viser.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -22,7 +22,15 @@ local function rigOf(c)
  local r={joints=joints,base={},cur={},phase=0,weight=0,aim=0};rigs[c]=r;return r
 end
+-- Look de la traînée (vidéo « Sword Combat 2 ») : croissant blanc au cœur, bleuté vers la queue, qui s'affine en s'effaçant
+local TRAIL_STYLE={Lifetime=.22,LightEmission=1,Brightness=2,
+ Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(.4,Color3.fromRGB(175,220,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(125,135,255))}),
+ Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,.3),NumberSequenceKeypoint.new(1,1)}),
+ WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,.15)})}
+local styled=setmetatable({},{__mode="k"})
 local function trail(tool,on)
  local h=tool and tool:FindFirstChild("Handle");local t=h and h:FindFirstChild("CombatTrail")
- if t then t.Enabled=on end
+ if not t then return end
+ if not styled[t]then styled[t]=true;for k,v in TRAIL_STYLE do t[k]=v end end
+ t.Enabled=on
 end
 RunService.PreAnimation:Connect(function()
@@ -30,5 +38,5 @@ RunService.PreAnimation:Connect(function()
   for name,cf in r.base do if r.joints[name].Parent then r.joints[name].Transform=cf end end
   table.clear(r.base)
-  if not c.Parent then trail(r.tool,false);rigs[c]=nil end
+  if not c.Parent then trail(r.tool,false);rigs[c]=nil;Anim.predicted[c]=nil end
  end
 end)
@@ -42,6 +50,15 @@ local function update(c,player,dt,now)
  if not enabled then tool=nil end
  local act=c:GetAttribute("Act");local t0=c:GetAttribute("ActT")
+ -- Son propre geste prédit (CombatInput) passe avant celui du serveur, sauf si le serveur a décidé autre chose depuis
+ local guess=Anim.predicted[c]
+ if guess then
+  local clip=Anim.CLIPS[guess.act]
+  if not clip or now-guess.t>=clip.length or(t0~=guess.seen and act~=guess.act)then Anim.predicted[c]=nil
+  else act,t0=guess.act,guess.t end
+ end
  local pose,offset,upper
  if t0 and act then pose,offset,upper=Anim.clipPose(act,now-t0)end
+ -- Nouveau geste : il partira de la pose affichée à cet instant (pas de saut quand un coup suit la garde)
+ if pose and(act~=r.clipAct or t0~=r.clipT0)then r.clipAct,r.clipT0,r.from=act,t0,table.clone(r.cur)end
  local reaction=pose and (act=="Touche"or act=="Projete"or act=="GardeBrisee")
  if tool~=r.tool then trail(r.tool,false);r.tool=tool;r.aim=0 end
@@ -63,6 +80,7 @@ local function update(c,player,dt,now)
   local attacking=pose and(act:sub(1,3)=="M1_"or act=="Lourd"or act=="ContreFrappe")
   local elapsed=t0 and now-t0 or math.huge
-  local hit=act=="Lourd"and .55 or act=="M1_4"and .26 or act=="ContreFrappe"and .09 or .18
-  trail(tool,attacking and elapsed>hit-.07 and elapsed<hit+.12 or false)
+  -- Traînée allumée pendant le passage de la lame (armé → frappe), puis elle s'efface seule (Lifetime)
+  local s0,s1;if attacking then s0,s1=Anim.strikeWindow(act)end
+  trail(tool,s0~=nil and elapsed>s0-.02 and elapsed<s1+.08)
   if pose then
    for j,cf in pose do if speed<2 or Anim.UPPER[j]or not upper and act:sub(1,4)=="Esq_"then target[j]=cf end end
@@ -73,18 +91,27 @@ local function update(c,player,dt,now)
   local aim=tool:GetAttribute("Aiming")or now<(tool:GetAttribute("DrawUntil")or 0)or elapsed<.45
   r.aim+=((aim and 1 or 0)-r.aim)*(1-math.exp(-16*dt))
-  for j in Anim.UPPER do target[j]=CFrame.identity:Lerp(bowPose[j]or CFrame.identity,r.aim)end
+  -- Sans viser, le haut du corps garde la marche normale (bras qui balancent) au lieu d'être figé
+  for j in Anim.UPPER do local base=r.joints[j].Transform;target[j]=base:Lerp(bowPose[j]or base,r.aim)end
   target.LeftShoulder=CFrame.Angles(math.rad(20),0,math.rad(-12)):Lerp(bowPose.LeftShoulder,r.aim)
   local release=math.clamp(1-elapsed/.25,0,1)
   target.RightElbow=target.RightElbow*CFrame.Angles(math.rad(-25*release),0,0)
-  local middle=tool.BowHandle:FindFirstChild("StringMiddle");local hand=c:FindFirstChild("RightHand")
+  local handle=tool:FindFirstChild("BowHandle")
+  local middle=handle and handle:FindFirstChild("StringMiddle");local hand=c:FindFirstChild("RightHand")
   if middle and hand then
    local grip=hand:FindFirstChild("RightGripAttachment")
-   middle.Position=Vector3.new(-1.47,0,0):Lerp(tool.BowHandle.CFrame:PointToObjectSpace(grip and grip.WorldPosition or hand.Position),r.aim*(1-release))
-   tool.BowHandle.NockedArrow.Enabled=r.aim>.1 and elapsed>.15
+   middle.Position=Vector3.new(-1.47,0,0):Lerp(handle.CFrame:PointToObjectSpace(grip and grip.WorldPosition or hand.Position),r.aim*(1-release))
+   local nocked=handle:FindFirstChild("NockedArrow");if nocked then nocked.Enabled=r.aim>.1 and elapsed>.15 end
   end
  end
  if reaction then target=pose;off=offset end
  if target.Root then target.Root=CFrame.new(off)*target.Root end
- local k=1-math.exp(-dt*(pose and 32 or 18))
+ -- Premier passage du geste : fondu depuis la pose de départ réelle (voir r.from)
+ if pose and r.from then
+  local first=Anim.CLIPS[act].keys[2][1]
+  local a=math.clamp((now-t0)/math.max(first,1e-3),0,1);a=a*a*(3-2*a)
+  if a<1 then for j,cf in target do local from=r.from[j];if from then target[j]=from:Lerp(cf,a)end end end
+ end
+ -- Lissage court pendant un geste (coups secs), plus doux le reste du temps
+ local k=1-math.exp(-dt*(pose and 50 or 18))
  for _,name in Anim.JOINTS do
   local joint=r.joints[name];local base=joint.Transform;r.base[name]=base
```

### Nouveau code complet

```lua
-- Place1 poses and locomotion, adapted to Grow tools and both R15 joint types.
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Anim=require(game.ReplicatedStorage:WaitForChild("ServantAnimations"))
local rigs={}
-- The source draw pose was calibrated on Saber; fit the draw hand to Grow's avatar.
local bowPose=table.clone(Anim.POSES.TIR[1])
bowPose.RightShoulder=CFrame.Angles(math.rad(40),math.rad(40),math.rad(50))
bowPose.RightElbow=CFrame.Angles(math.rad(115),0,0)
local function rigOf(c)
 if rigs[c]then
  local intact=true
  for _,j in rigs[c].joints do if not j:IsDescendantOf(c)then intact=false;break end end
  if intact then return rigs[c]end
  rigs[c]=nil
 end
 local joints={}
 for _,j in c:GetDescendants()do
  if j:IsA("Motor6D")or j:IsA("AnimationConstraint")then joints[j.Name]=j end
 end
 for _,name in Anim.JOINTS do if not joints[name]then return end end
 local r={joints=joints,base={},cur={},phase=0,weight=0,aim=0};rigs[c]=r;return r
end
-- Look de la traînée (vidéo « Sword Combat 2 ») : croissant blanc au cœur, bleuté vers la queue, qui s'affine en s'effaçant
local TRAIL_STYLE={Lifetime=.22,LightEmission=1,Brightness=2,
 Color=ColorSequence.new({ColorSequenceKeypoint.new(0,Color3.fromRGB(255,255,255)),ColorSequenceKeypoint.new(.4,Color3.fromRGB(175,220,255)),ColorSequenceKeypoint.new(1,Color3.fromRGB(125,135,255))}),
 Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),NumberSequenceKeypoint.new(.5,.3),NumberSequenceKeypoint.new(1,1)}),
 WidthScale=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(1,.15)})}
local styled=setmetatable({},{__mode="k"})
local function trail(tool,on)
 local h=tool and tool:FindFirstChild("Handle");local t=h and h:FindFirstChild("CombatTrail")
 if not t then return end
 if not styled[t]then styled[t]=true;for k,v in TRAIL_STYLE do t[k]=v end end
 t.Enabled=on
end
RunService.PreAnimation:Connect(function()
 for c,r in rigs do
  for name,cf in r.base do if r.joints[name].Parent then r.joints[name].Transform=cf end end
  table.clear(r.base)
  if not c.Parent then trail(r.tool,false);rigs[c]=nil;Anim.predicted[c]=nil end
 end
end)
local function update(c,player,dt,now)
 local h=c:FindFirstChildOfClass("Humanoid");local root=c:FindFirstChild("HumanoidRootPart")
 if not h or not root then return end
 local r=rigOf(c);if not r then return end
 local tool=c:FindFirstChildOfClass("Tool")
 if tool and tool.Name~="EpeeTest"and tool.Name~="Arc"then tool=nil end
 local enabled=h.Health>0 and not h.Sit and h:GetState()~=Enum.HumanoidStateType.Swimming
 if not enabled then tool=nil end
 local act=c:GetAttribute("Act");local t0=c:GetAttribute("ActT")
 -- Son propre geste prédit (CombatInput) passe avant celui du serveur, sauf si le serveur a décidé autre chose depuis
 local guess=Anim.predicted[c]
 if guess then
  local clip=Anim.CLIPS[guess.act]
  if not clip or now-guess.t>=clip.length or(t0~=guess.seen and act~=guess.act)then Anim.predicted[c]=nil
  else act,t0=guess.act,guess.t end
 end
 local pose,offset,upper
 if t0 and act then pose,offset,upper=Anim.clipPose(act,now-t0)end
 -- Nouveau geste : il partira de la pose affichée à cet instant (pas de saut quand un coup suit la garde)
 if pose and(act~=r.clipAct or t0~=r.clipT0)then r.clipAct,r.clipT0,r.from=act,t0,table.clone(r.cur)end
 local reaction=pose and (act=="Touche"or act=="Projete"or act=="GardeBrisee")
 if tool~=r.tool then trail(r.tool,false);r.tool=tool;r.aim=0 end
 local active=enabled and(tool or reaction)
 r.weight=math.clamp(r.weight+(active and 1 or -1)*dt/ .15,0,1)
 if r.weight==0 then table.clear(r.cur);return end
 local target={};local off=Vector3.zero
 if tool and tool.Name=="EpeeTest"then
  local vel=root.AssemblyLinearVelocity*Vector3.new(1,0,1);local speed=vel.Magnitude
  local dir=Vector2.new(vel:Dot(root.CFrame.RightVector),vel:Dot(root.CFrame.LookVector))
  if speed>.1 then dir/=speed end
  local sprint=player and player:GetAttribute("SprintActif")and speed>12
  r.phase+=dt*speed*(sprint and .42 or .55)
  target,off=Anim.locomotion(r,dir,speed,sprint,h.FloorMaterial==Enum.Material.Air,now)
  if c:GetAttribute("Blocking")then
   for j,cf in Anim.POSES.BLOC[1]do if speed<2 or Anim.UPPER[j]then target[j]=cf end end
   if speed<2 then off=Anim.POSES.BLOC[2]end
  end
  local attacking=pose and(act:sub(1,3)=="M1_"or act=="Lourd"or act=="ContreFrappe")
  local elapsed=t0 and now-t0 or math.huge
  -- Traînée allumée pendant le passage de la lame (armé → frappe), puis elle s'efface seule (Lifetime)
  local s0,s1;if attacking then s0,s1=Anim.strikeWindow(act)end
  trail(tool,s0~=nil and elapsed>s0-.02 and elapsed<s1+.08)
  if pose then
   for j,cf in pose do if speed<2 or Anim.UPPER[j]or not upper and act:sub(1,4)=="Esq_"then target[j]=cf end end
   if speed<2 or act:sub(1,4)=="Esq_"then off=offset end
  end
 elseif tool then
  local shot=tool:GetAttribute("ShotAt");local elapsed=shot and now-shot or math.huge
  local aim=tool:GetAttribute("Aiming")or now<(tool:GetAttribute("DrawUntil")or 0)or elapsed<.45
  r.aim+=((aim and 1 or 0)-r.aim)*(1-math.exp(-16*dt))
  -- Sans viser, le haut du corps garde la marche normale (bras qui balancent) au lieu d'être figé
  for j in Anim.UPPER do local base=r.joints[j].Transform;target[j]=base:Lerp(bowPose[j]or base,r.aim)end
  target.LeftShoulder=CFrame.Angles(math.rad(20),0,math.rad(-12)):Lerp(bowPose.LeftShoulder,r.aim)
  local release=math.clamp(1-elapsed/.25,0,1)
  target.RightElbow=target.RightElbow*CFrame.Angles(math.rad(-25*release),0,0)
  local handle=tool:FindFirstChild("BowHandle")
  local middle=handle and handle:FindFirstChild("StringMiddle");local hand=c:FindFirstChild("RightHand")
  if middle and hand then
   local grip=hand:FindFirstChild("RightGripAttachment")
   middle.Position=Vector3.new(-1.47,0,0):Lerp(handle.CFrame:PointToObjectSpace(grip and grip.WorldPosition or hand.Position),r.aim*(1-release))
   local nocked=handle:FindFirstChild("NockedArrow");if nocked then nocked.Enabled=r.aim>.1 and elapsed>.15 end
  end
 end
 if reaction then target=pose;off=offset end
 if target.Root then target.Root=CFrame.new(off)*target.Root end
 -- Premier passage du geste : fondu depuis la pose de départ réelle (voir r.from)
 if pose and r.from then
  local first=Anim.CLIPS[act].keys[2][1]
  local a=math.clamp((now-t0)/math.max(first,1e-3),0,1);a=a*a*(3-2*a)
  if a<1 then for j,cf in target do local from=r.from[j];if from then target[j]=from:Lerp(cf,a)end end end
 end
 -- Lissage court pendant un geste (coups secs), plus doux le reste du temps
 local k=1-math.exp(-dt*(pose and 50 or 18))
 for _,name in Anim.JOINTS do
  local joint=r.joints[name];local base=joint.Transform;r.base[name]=base
  local goal=target[name]or base
  local cur=(r.cur[name]or base):Lerp(goal,k);r.cur[name]=cur
  joint.Transform=base:Lerp(cur,r.weight)
 end
end
RunService.PreSimulation:Connect(function(dt)
 local now=workspace:GetServerTimeNow()
 for _,p in Players:GetPlayers()do if p.Character then update(p.Character,p,dt,now)end end
 local map=workspace:FindFirstChild("Map");local dummy=map and map:FindFirstChild("JoueurTest")
 if dummy then update(dummy,nil,dt,now)end
end)
assert(#Anim.JOINTS==15 and Anim.CLIPS.M1_4 and Anim.POSES.TIR,"Place1 animation contract")
```


---

## 3. `ReplicatedStorage.ServantAnimations` (ModuleScript)

Coups secs (frappe qui part d'un coup) ; strikeWindow() ; predict() retient le dernier geste serveur.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -1,5 +1,5 @@
 -- Animations des Servants façon VV: Ultimatum : garde, marche, sprint, combo de 4 coups, attaque lourde, blocage,
 -- déviation, contre, esquives, réactions aux coups. Poses calculées (main, lame, pieds au sol) sur le modèle Saber
--- avec ServerStorage.AtelierClaude.SolveurPoses. Lues par StarterPlayerScripts.AnimationClient.
+-- avec ServerStorage.AtelierClaude.SolveurPoses. Lues par StarterPlayerScripts.WeaponAnimations.
 local Anim = {}
 
@@ -109,4 +109,22 @@ Anim.ARCHER = { M1_1 = "Tir", M1_2 = "Tir", M1_3 = "Tir", M1_4 = "Tir" }
 
 local function smooth(x) return x * x * (3 - 2 * x) end
+-- Coups secs (vidéo « Sword Combat 2 ») : la frappe part d'un coup puis freine. Armé et retour en garde restent doux.
+local function snap(x) return 1 - (1 - x) ^ 3 end
+local function isImpact(poseName)
+	return string.find(poseName, "FRAPPE", 1, true) ~= nil or string.sub(poseName, 1, 4) == "ESQ_"
+		or poseName == "TOUCHE" or poseName == "GARDE_BRISEE" or poseName == "DEVIATION"
+end
+
+-- Fenêtre de la frappe (début et fin du passage vers la première pose FRAPPE), en secondes ; nil sans frappe.
+-- Sert à la traînée de la lame et au petit pas en avant.
+function Anim.strikeWindow(name)
+	local c = Anim.CLIPS[name]
+	if not c then return nil end
+	for k = 2, #c.keys do
+		local a, b = c.keys[k - 1], c.keys[k]
+		if a[2] ~= b[2] and string.find(b[2], "FRAPPE", 1, true) then return a[1], b[1] end
+	end
+	return nil
+end
 
 -- Pose d'un enchaînement au temps t (nil si terminé)
@@ -120,5 +138,6 @@ function Anim.clipPose(name, t)
 	end
 	local a, b = keys[i], keys[i + 1]
-	local x = smooth(math.clamp((t - a[1]) / math.max(1e-3, b[1] - a[1]), 0, 1))
+	local raw = math.clamp((t - a[1]) / math.max(1e-3, b[1] - a[1]), 0, 1)
+	local x = if a[2] ~= b[2] and isImpact(b[2]) then snap(raw) else smooth(raw)
 	local pa, pb = P[a[2]], P[b[2]]
 	local out = {}
@@ -171,8 +190,10 @@ P.SPRINT_HAUT = { RightShoulder = A(-40, 80, 0), RightElbow = A(0), RightWrist =
 	LeftElbow = A(132), Waist = A(-5, 0, 0) }
 
--- Prédiction locale : le joueur voit son propre geste sans attendre le serveur
+-- Prédiction locale : le joueur voit son propre geste sans attendre le serveur (appelée par CombatInput).
+-- seen = dernier geste serveur connu au moment de prédire : tout geste serveur plus récent et différent
+-- (coup reçu, geste refusé…) remplace la prédiction dans WeaponAnimations.
 Anim.predicted = {}
 function Anim.predict(character, act)
-	Anim.predicted[character] = { act = act, t = workspace:GetServerTimeNow() }
+	Anim.predicted[character] = { act = act, t = workspace:GetServerTimeNow(), seen = character:GetAttribute("ActT") }
 end
 
```

### Nouveau code complet

```lua
-- Animations des Servants façon VV: Ultimatum : garde, marche, sprint, combo de 4 coups, attaque lourde, blocage,
-- déviation, contre, esquives, réactions aux coups. Poses calculées (main, lame, pieds au sol) sur le modèle Saber
-- avec ServerStorage.AtelierClaude.SolveurPoses. Lues par StarterPlayerScripts.WeaponAnimations.
local Anim = {}

local function A(x, y, z) return CFrame.Angles(math.rad(x), math.rad(y or 0), math.rad(z or 0)) end
local V = Vector3.new

Anim.JOINTS = {"Root", "Waist", "Neck", "LeftShoulder", "RightShoulder", "LeftElbow", "RightElbow", "LeftWrist", "RightWrist",
	"LeftHip", "RightHip", "LeftKnee", "RightKnee", "LeftAnkle", "RightAnkle"}
Anim.UPPER = { Waist = true, Neck = true, LeftShoulder = true, RightShoulder = true, LeftElbow = true, RightElbow = true,
	LeftWrist = true, RightWrist = true }

-- Poses : { articulations, décalage du bassin (avant = Z négatif) }
local P = {}
local function pose(name, root, waist, offset, joints)
	joints.Root, joints.Waist = root, waist
	P[name] = { joints, offset }
end
pose("GARDE", A(-5), A(0, 10, 0), V(0, -0.2, 0), { RightShoulder = A(2, 0, -22), RightElbow = A(82), RightWrist = A(-98, 0, 24),
	LeftShoulder = A(-18, 20, 40), LeftElbow = A(80), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_1_ARME", A(-5), A(0, -30, 0), V(0, -0.2, 0), { RightShoulder = A(88, -20, -54), RightElbow = A(120), RightWrist = A(-90, 0, -38),
	LeftShoulder = A(-40, 10, 48), LeftElbow = A(136), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_1_FRAPPE", A(-12), A(0, 30, 0), V(0, -0.35, -0.6), { RightShoulder = A(-20, -26, -94), RightElbow = A(28), RightWrist = A(-60, 0, 32),
	LeftShoulder = A(-50, 26, 2), LeftElbow = A(80), LeftHip = A(50, 0, -4), LeftKnee = A(-8), LeftAnkle = A(-29),
	RightHip = A(10, 0, 4), RightKnee = A(-50), RightAnkle = A(50) })
pose("M1_2_ARME", A(-5), A(0, 35, 0), V(0, -0.25, 0), { RightShoulder = A(102, 40, -62), RightElbow = A(40), RightWrist = A(-88, 0, -36),
	LeftShoulder = A(-22, 2, 28), LeftElbow = A(100), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4),
	RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
pose("M1_2_FRAPPE", A(-10), A(0, -35, 0), V(0, -0.3, -0.6), { RightShoulder = A(40, -62, -40), RightElbow = A(66), RightWrist = A(-98, 0, -14),
	LeftShoulder = A(-72, -28, 60), LeftElbow = A(140), LeftHip = A(50, 0, -4), LeftKnee = A(-18), LeftAnkle = A(-21),
	RightHip = A(-8, 0, 4), RightKnee = A(-22), RightAnkle = A(40) })
pose("M1_3_ARME", A(-15), A(-5, -15, 0), V(0, -0.5, 0), { RightShoulder = A(-18, -40, -76), RightElbow = A(60), RightWrist = A(-90, 0, 32),
	LeftShoulder = A(-70, -18, 26), LeftElbow = A(140), LeftHip = A(80, 0, -4), LeftKnee = A(-62), LeftAnkle = A(-2),
	RightHip = A(30, 0, 4), RightKnee = A(-70), RightAnkle = A(50) })
pose("M1_3_FRAPPE", A(5), A(5, 10, 0), V(0, 0.1, -0.4), { RightShoulder = A(60, -26, -90), RightElbow = A(82), RightWrist = A(-102, 0, 98),
	LeftShoulder = A(-66, 34, 48), LeftElbow = A(98), LeftHip = A(10, 0, -2), LeftKnee = A(-2), LeftAnkle = A(-12),
	RightHip = A(-22, 0, 2), RightKnee = A(-8), RightAnkle = A(25) })
pose("M1_4_ARME", A(5), A(8, 0, 0), V(0, 0.1, 0), { RightShoulder = A(114, 40, -40), RightElbow = A(80), RightWrist = A(-30, 0, 70),
	LeftShoulder = A(78, 0, 80), LeftElbow = A(78), LeftHip = A(10, 0, -2), LeftKnee = A(-10), LeftAnkle = A(-4),
	RightHip = A(-20, 0, 2), RightKnee = A(2), RightAnkle = A(13) })
pose("M1_4_FRAPPE", A(-20), A(-15, 0, 0), V(0, -0.9, -1.2), { RightShoulder = A(-32, 76, -60), RightElbow = A(112), RightWrist = A(-34, 0, -96),
	LeftShoulder = A(-70, -60, 76), LeftElbow = A(108), LeftHip = A(100, 0, -4), LeftKnee = A(-44), LeftAnkle = A(-36),
	RightHip = A(10, 0, 4), RightKnee = A(-72), RightAnkle = A(50) })
pose("LOURD_ARME", A(-10), A(0, -45, 0), V(0, -0.6, 0.3), { RightShoulder = A(118, -66, -18), RightElbow = A(116), RightWrist = A(-100, 0, 96),
	LeftShoulder = A(-18, -14, -20), LeftElbow = A(156), LeftHip = A(78, 0, -6), LeftKnee = A(-38), LeftAnkle = A(-29),
	RightHip = A(22, 0, 10), RightKnee = A(-74), RightAnkle = A(50) })
pose("LOURD_FRAPPE", A(-18), A(-5, 35, 0), V(0, -0.8, -1.5), { RightShoulder = A(16, 32, -112), RightElbow = A(52), RightWrist = A(-30, 0, -34),
	LeftShoulder = A(16, 40, -60), LeftElbow = A(0), LeftHip = A(100, 0, -4), LeftKnee = A(-50), LeftAnkle = A(-31),
	RightHip = A(-20, 0, 4), RightKnee = A(-28), RightAnkle = A(50) })
pose("BLOC", A(-6), A(0, 15, 0), V(0, -0.3, 0), { RightShoulder = A(24, 34, 74), RightElbow = A(126), RightWrist = A(-90, 0, -74),
	LeftShoulder = A(78, -10, 60), LeftElbow = A(80), LeftHip = A(58, 0, -4), LeftKnee = A(-54), LeftAnkle = A(1),
	RightHip = A(18, 0, 4), RightKnee = A(-58), RightAnkle = A(45) })
pose("DEVIATION", A(-4), A(0, -20, 0), V(0, -0.25, 0), { RightShoulder = A(106, 10, -28), RightElbow = A(0), RightWrist = A(-38, 0, -78),
	LeftShoulder = A(-36, 10, 60), LeftElbow = A(132), LeftHip = A(50, 0, -4), LeftKnee = A(-46), LeftAnkle = A(0),
	RightHip = A(10, 0, 4), RightKnee = A(-48), RightAnkle = A(41) })
pose("CONTRE_GARDE", A(-12), A(0, -30, 0), V(0, -0.6, 0.2), { RightShoulder = A(-30, 40, -20), RightElbow = A(120), RightWrist = A(90, 0, 70),
	LeftShoulder = A(42, -50, 40), LeftElbow = A(82), LeftHip = A(80, 0, -8), LeftKnee = A(-48), LeftAnkle = A(-19),
	RightHip = A(34, 0, 12), RightKnee = A(-82), RightAnkle = A(50) })
pose("CONTRE_FRAPPE", A(-15), A(0, 40, 0), V(0, -0.6, -2), { RightShoulder = A(8, 14, -102), RightElbow = A(12), RightWrist = A(-4, 0, -2),
	LeftShoulder = A(24, 40, -60), LeftElbow = A(0), LeftHip = A(82, 0, -4), LeftKnee = A(-42), LeftAnkle = A(-24),
	RightHip = A(-34, 0, 4), RightKnee = A(2), RightAnkle = A(47) })
pose("TOUCHE", A(12), A(10, 15, 0), V(0, -0.2, 0.3), { RightShoulder = A(20, -44, -2), RightElbow = A(48), RightWrist = A(-68, 0, -88),
	LeftShoulder = A(4, 10, 42), LeftElbow = A(110), LeftHip = A(20, 0, -4), LeftKnee = A(-40), LeftAnkle = A(7),
	RightHip = A(2, 0, 4), RightKnee = A(-48), RightAnkle = A(33) })
pose("GARDE_BRISEE", A(18), A(15, -10, 0), V(0, -0.5, 0.6), { RightShoulder = A(114, -40, -4), RightElbow = A(0), RightWrist = A(-32, 0, 12),
	LeftShoulder = A(60, 0, -18), LeftElbow = A(60), LeftHip = A(46, 0, -6), LeftKnee = A(-82), LeftAnkle = A(17),
	RightHip = A(12, 0, 6), RightKnee = A(-82), RightAnkle = A(50) })
-- Esquives : l'épée reste en garde, le corps se jette dans la direction
local function dash(name, root, offset, legs)
	local j = table.clone(P.GARDE[1])
	j.Root = root
	for k, v in legs do j[k] = v end
	P[name] = { j, offset }
end
dash("ESQ_AVANT", A(-28), V(0, -0.5, 0), { LeftHip = A(70), LeftKnee = A(-80), LeftAnkle = A(30), RightHip = A(-10), RightKnee = A(-60), RightAnkle = A(50) })
dash("ESQ_ARRIERE", A(16), V(0, -0.4, 0), { LeftHip = A(20), LeftKnee = A(-60), LeftAnkle = A(20), RightHip = A(55), RightKnee = A(-85), RightAnkle = A(30) })
dash("ESQ_GAUCHE", A(-6, 0, 22), V(0, -0.4, 0), { LeftHip = A(30, 0, -25), LeftKnee = A(-60), RightHip = A(10, 0, 30), RightKnee = A(-40) })
dash("ESQ_DROITE", A(-6, 0, -22), V(0, -0.4, 0), { LeftHip = A(10, 0, -30), LeftKnee = A(-40), RightHip = A(30, 0, 25), RightKnee = A(-60) })
-- Archer : tir à l'arc (arc dans la main gauche)
pose("TIR", A(-4), A(0, -35, 0), V(0, -0.2, 0), { LeftShoulder = A(90, 0, -15), LeftElbow = A(0), RightShoulder = A(95, 40, 0),
	RightElbow = A(135), LeftHip = A(50, 0, -4), LeftKnee = A(-50), LeftAnkle = A(4), RightHip = A(10, 0, 4), RightKnee = A(-40), RightAnkle = A(34) })
Anim.POSES = P

-- Enchaînements : { temps, pose } ; length = durée totale ; upper = seul le haut du corps quand on se déplace
local function clip(length, keys, upper) return { length = length, keys = keys, upper = upper } end
Anim.CLIPS = {
	M1_1 = clip(0.6, { {0, "GARDE"}, {0.1, "M1_1_ARME"}, {0.18, "M1_1_FRAPPE"}, {0.4, "M1_1_FRAPPE"}, {0.6, "GARDE"} }),
	M1_2 = clip(0.6, { {0, "M1_1_FRAPPE"}, {0.1, "M1_2_ARME"}, {0.18, "M1_2_FRAPPE"}, {0.4, "M1_2_FRAPPE"}, {0.6, "GARDE"} }),
	M1_3 = clip(0.6, { {0, "M1_2_FRAPPE"}, {0.1, "M1_3_ARME"}, {0.18, "M1_3_FRAPPE"}, {0.4, "M1_3_FRAPPE"}, {0.6, "GARDE"} }),
	M1_4 = clip(1.05, { {0, "M1_3_FRAPPE"}, {0.16, "M1_4_ARME"}, {0.26, "M1_4_FRAPPE"}, {0.7, "M1_4_FRAPPE"}, {1.05, "GARDE"} }),
	Lourd = clip(1.2, { {0, "GARDE"}, {0.32, "LOURD_ARME"}, {0.45, "LOURD_ARME"}, {0.55, "LOURD_FRAPPE"}, {0.9, "LOURD_FRAPPE"}, {1.2, "GARDE"} }),
	Deviation = clip(0.4, { {0, "BLOC"}, {0.06, "DEVIATION"}, {0.22, "DEVIATION"}, {0.4, "BLOC"} }, true),
	Contre = clip(0.7, { {0, "GARDE"}, {0.08, "CONTRE_GARDE"}, {0.48, "CONTRE_GARDE"}, {0.7, "GARDE"} }),
	ContreFrappe = clip(0.8, { {0, "CONTRE_GARDE"}, {0.09, "CONTRE_FRAPPE"}, {0.55, "CONTRE_FRAPPE"}, {0.8, "GARDE"} }),
	Touche = clip(0.45, { {0, "GARDE"}, {0.06, "TOUCHE"}, {0.3, "TOUCHE"}, {0.45, "GARDE"} }),
	GardeBrisee = clip(1.35, { {0, "BLOC"}, {0.1, "GARDE_BRISEE"}, {1.1, "GARDE_BRISEE"}, {1.35, "GARDE"} }),
	Projete = clip(0.9, { {0, "TOUCHE"}, {0.1, "GARDE_BRISEE"}, {0.7, "GARDE_BRISEE"}, {0.9, "GARDE"} }),
	Esq_Avant = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_AVANT"}, {0.22, "ESQ_AVANT"}, {0.32, "GARDE"} }),
	Esq_Arriere = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_ARRIERE"}, {0.22, "ESQ_ARRIERE"}, {0.32, "GARDE"} }),
	Esq_Gauche = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_GAUCHE"}, {0.22, "ESQ_GAUCHE"}, {0.32, "GARDE"} }),
	Esq_Droite = clip(0.32, { {0, "GARDE"}, {0.05, "ESQ_DROITE"}, {0.22, "ESQ_DROITE"}, {0.32, "GARDE"} }),
	Tir = clip(0.6, { {0, "GARDE"}, {0.12, "TIR"}, {0.45, "TIR"}, {0.6, "GARDE"} }),
}
-- Archer : ses attaques de base sont des tirs
Anim.ARCHER = { M1_1 = "Tir", M1_2 = "Tir", M1_3 = "Tir", M1_4 = "Tir" }

local function smooth(x) return x * x * (3 - 2 * x) end
-- Coups secs (vidéo « Sword Combat 2 ») : la frappe part d'un coup puis freine. Armé et retour en garde restent doux.
local function snap(x) return 1 - (1 - x) ^ 3 end
local function isImpact(poseName)
	return string.find(poseName, "FRAPPE", 1, true) ~= nil or string.sub(poseName, 1, 4) == "ESQ_"
		or poseName == "TOUCHE" or poseName == "GARDE_BRISEE" or poseName == "DEVIATION"
end

-- Fenêtre de la frappe (début et fin du passage vers la première pose FRAPPE), en secondes ; nil sans frappe.
-- Sert à la traînée de la lame et au petit pas en avant.
function Anim.strikeWindow(name)
	local c = Anim.CLIPS[name]
	if not c then return nil end
	for k = 2, #c.keys do
		local a, b = c.keys[k - 1], c.keys[k]
		if a[2] ~= b[2] and string.find(b[2], "FRAPPE", 1, true) then return a[1], b[1] end
	end
	return nil
end

-- Pose d'un enchaînement au temps t (nil si terminé)
function Anim.clipPose(name, t)
	local c = Anim.CLIPS[name]
	if not c or t < 0 or t >= c.length then return nil end
	local keys = c.keys
	local i = #keys - 1
	for k = 1, #keys - 1 do
		if t < keys[k + 1][1] then i = k break end
	end
	local a, b = keys[i], keys[i + 1]
	local raw = math.clamp((t - a[1]) / math.max(1e-3, b[1] - a[1]), 0, 1)
	local x = if a[2] ~= b[2] and isImpact(b[2]) then snap(raw) else smooth(raw)
	local pa, pb = P[a[2]], P[b[2]]
	local out = {}
	for _, j in Anim.JOINTS do
		out[j] = (pa[1][j] or CFrame.identity):Lerp(pb[1][j] or CFrame.identity, x)
	end
	return out, pa[2]:Lerp(pb[2], x), c.upper
end

-- Déplacements : garde au repos (respiration), marche, sprint, saut. dir = (droite, avant) dans le repère du perso.
function Anim.locomotion(state, dir, speed, sprinting, airborne, now)
	local base = P.GARDE[1]
	local out = table.clone(base)
	local offset = P.GARDE[2]
	if airborne then
		out.LeftHip, out.LeftKnee, out.RightHip, out.RightKnee = A(55), A(-75), A(20), A(-50)
		return out, offset + V(0, 0.2, 0)
	end
	if speed < 1.5 then -- respiration
		local b = math.sin(now * 2.2)
		out.Waist = base.Waist * A(b * 1.5, 0, 0)
		return out, offset + V(0, b * 0.04, 0)
	end
	local ph = state.phase
	local f, r = dir.Y, dir.X
	local amp = if sprinting then 50 else 32
	local s = math.sin(ph)
	local function legs(side, sgn)
		local sw = s * sgn
		local lift = math.max(0, -math.cos(ph) * sgn)
		out[side .. "Hip"] = A(sw * amp * f + (if sprinting then 15 else 8), 0, sw * amp * r * 0.6)
		out[side .. "Knee"] = A(-12 - lift * (if sprinting then 80 else 45))
		out[side .. "Ankle"] = A(lift * 20)
	end
	legs("Left", 1)
	legs("Right", -1)
	local bob = math.abs(math.cos(ph)) * (if sprinting then 0.25 else 0.12)
	if sprinting then
		local sp = P.SPRINT_HAUT
		for k, v in sp do out[k] = v end
		out.Root = A(-18)
		out.LeftShoulder = sp.LeftShoulder * A(s * 30, 0, 0)
	else
		out.LeftShoulder = base.LeftShoulder * A(-s * 18 * f, 0, 0)
		out.Root = A(-5 - 6 * f)
	end
	return out, offset + V(0, bob - 0.1, 0)
end
P.SPRINT_HAUT = { RightShoulder = A(-40, 80, 0), RightElbow = A(0), RightWrist = A(-90, 0, -48), LeftShoulder = A(-48, -24, 24),
	LeftElbow = A(132), Waist = A(-5, 0, 0) }

-- Prédiction locale : le joueur voit son propre geste sans attendre le serveur (appelée par CombatInput).
-- seen = dernier geste serveur connu au moment de prédire : tout geste serveur plus récent et différent
-- (coup reçu, geste refusé…) remplace la prédiction dans WeaponAnimations.
Anim.predicted = {}
function Anim.predict(character, act)
	Anim.predicted[character] = { act = act, t = workspace:GetServerTimeNow(), seen = character:GetAttribute("ActT") }
end

return Anim
```


---

## 4. `StarterPack.EpeeTest.EpeeCombatServer` (Script)

Tampon de clic 0,15 s, garde tenue relevée à la fin du geste, plus de bond côté serveur.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -9,4 +9,8 @@ local nextDash,nextCounter,nextRequest=0,0,0
 local generation=0
 local ownerCharacter
+local BUFFER=.15 -- clic reçu juste avant la fin du geste : gardé et joué dès la fin (aucun clic perdu)
+local TOLERANCE=.1 -- marge réseau sur les recharges : le client prédit le même calendrier (CombatInput)
+local queued=false
+local wantBlock=false -- garde maintenue par le joueur (clic droit / L2 tenu)
 local function valid(character)
  local h=character and character:FindFirstChildOfClass("Humanoid")
@@ -32,5 +36,12 @@ end
 local function attack(heavy)
  local character=Tool.Parent;local now=os.clock()
- if not valid(character)or now<nextAttack or character:GetAttribute("Blocking")then return end
+ if not valid(character)or wantBlock or character:GetAttribute("Blocking")then return end
+ if now<nextAttack then
+  if not queued and nextAttack-now<=BUFFER then
+   queued=true;local token=generation
+   task.delay(nextAttack-now,function()queued=false;if generation==token then attack(heavy)end end)
+  end
+  return
+ end
  combo=heavy and 0 or(now-lastAttack<1.3 and combo%4+1 or 1);lastAttack=now
  local act=heavy and "Lourd"or "M1_"..combo
@@ -47,5 +58,5 @@ Tool.Activated:Connect(function()attack(false)end)
 Tool.Equipped:Connect(function()ownerCharacter=Tool.Parent end)
 Tool.Unequipped:Connect(function()
- generation+=1
+ generation+=1;wantBlock=false
  if ownerCharacter then
   Combat.setBlocking(ownerCharacter,false);ownerCharacter:SetAttribute("CounterUntil",0)
@@ -58,4 +69,5 @@ Request.OnServerEvent:Connect(function(player,action,arg)
  local character=player.Character
  if Tool.Parent~=character then return end
+ if action=="Block"then wantBlock=arg==true end
  if action=="Block"and arg==false then Combat.setBlocking(character,false);return end
  local now=os.clock()
@@ -65,9 +77,9 @@ Request.OnServerEvent:Connect(function(player,action,arg)
  elseif action=="Block"and arg==true and now>=nextAttack then
   if not character:GetAttribute("Blocking")then Combat.setBlocking(character,true)end
- elseif action=="Counter"and now>=nextCounter and now>=nextAttack then
+ elseif action=="Counter"and now>=nextCounter-TOLERANCE and now>=nextAttack-TOLERANCE then
   nextCounter=now+2;nextAttack=now+.7;generation+=1
   Combat.setBlocking(character,false);character:SetAttribute("CounterUntil",now+.48)
   character:SetAttribute("CounterDamage",30);Combat.setAct(character,"Contre")
- elseif action=="Dash"and now>=nextDash and typeof(arg)=="Vector3"then
+ elseif action=="Dash"and now>=nextDash-TOLERANCE and typeof(arg)=="Vector3"then
   local flat=Vector3.new(arg.X,0,arg.Z);local magnitude=flat.Magnitude
   if magnitude~=magnitude or magnitude<.01 or magnitude>2 then return end
@@ -79,23 +91,13 @@ Request.OnServerEvent:Connect(function(player,action,arg)
   local f,r=dir:Dot(root.CFrame.LookVector),dir:Dot(root.CFrame.RightVector)
   Combat.setAct(character,"Esq_"..(math.abs(f)>=math.abs(r)and(f>=0 and "Avant"or"Arriere")or(r>=0 and"Droite"or"Gauche")))
-  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character}
-  local wall=workspace:Raycast(root.Position,dir*14,params)
-  local speed=wall and math.max(0,(wall.Distance-2)/.18)or 75
-  local attachment=Instance.new("Attachment");attachment.Parent=root
-  local velocity=Instance.new("LinearVelocity");velocity.Attachment0=attachment
-  velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
-  velocity.PrimaryTangentAxis=Vector3.xAxis;velocity.SecondaryTangentAxis=Vector3.zAxis
-  velocity.PlaneVelocity=Vector2.new(dir.X,dir.Z)*speed;velocity.MaxForce=100000;velocity.Parent=root
-  task.delay(.18,function()
-   velocity:Destroy();attachment:Destroy()
-   if root.Parent then local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)end
-  end)
+  -- Le bond lui-même est joué par CombatInput : le client possède la physique de son personnage,
+  -- il part donc tout de suite au lieu d'attendre l'aller-retour réseau.
  end
 end)
-local tickTime=0
-RunService.Heartbeat:Connect(function(dt)
- tickTime+=dt;if tickTime<.1 then return end;local step=tickTime;tickTime=0
+-- Garde tenue pendant un geste : elle se lève dès que le geste est fini (la posture se récupère dans GrowCombat)
+RunService.Heartbeat:Connect(function()
+ if not wantBlock then return end
  local character=Tool.Parent
- if character:FindFirstChildOfClass("Humanoid")then Combat.recoverPosture(character,step)end
+ if valid(character)and not character:GetAttribute("Blocking")and os.clock()>=nextAttack then Combat.setBlocking(character,true)end
 end)
 assert(Anim.CLIPS.M1_4.length>.26 and Anim.CLIPS.Lourd.length>.55,"Damage timing must stay inside source clips")
```

### Nouveau code complet

```lua
local Tool=script.Parent
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Combat=require(game.ServerScriptService:WaitForChild("GrowCombat"))
local Anim=require(game.ReplicatedStorage:WaitForChild("ServantAnimations"))
local Request=Tool:WaitForChild("CombatRequest")
local nextAttack,lastAttack,combo=0,-math.huge,0
local nextDash,nextCounter,nextRequest=0,0,0
local generation=0
local ownerCharacter
local BUFFER=.15 -- clic reçu juste avant la fin du geste : gardé et joué dès la fin (aucun clic perdu)
local TOLERANCE=.1 -- marge réseau sur les recharges : le client prédit le même calendrier (CombatInput)
local queued=false
local wantBlock=false -- garde maintenue par le joueur (clic droit / L2 tenu)
local function valid(character)
 local h=character and character:FindFirstChildOfClass("Humanoid")
 return Tool.Parent==character and h and h.Health>0 and not Combat.isStunned(character)
end
local function damage(character,amount,heavy)
 local root=character:FindFirstChild("HumanoidRootPart");if not root then return end
 local query=OverlapParams.new();query.FilterType=Enum.RaycastFilterType.Exclude;query.FilterDescendantsInstances={character}
 local rays=RaycastParams.new();rays.FilterType=Enum.RaycastFilterType.Exclude;rays.FilterDescendantsInstances={character}
 local seen={}
 for _,part in workspace:GetPartBoundsInBox(root.CFrame*CFrame.new(0,0,-3.5),Vector3.new(5,5,7),query)do
  local model=part:FindFirstAncestorOfClass("Model")
  local h=model and model:FindFirstChildOfClass("Humanoid")
  if h and h.Health>0 and not seen[h]then
   seen[h]=true
   local ray=workspace:Raycast(root.Position,part.Position-root.Position,rays)
   if not ray or ray.Instance:IsDescendantOf(model)then
    Combat.damageTarget(model,amount,character,{stun=.18,posture=heavy and 35 or 14,red=heavy})
   end
  end
 end
end
local function attack(heavy)
 local character=Tool.Parent;local now=os.clock()
 if not valid(character)or wantBlock or character:GetAttribute("Blocking")then return end
 if now<nextAttack then
  if not queued and nextAttack-now<=BUFFER then
   queued=true;local token=generation
   task.delay(nextAttack-now,function()queued=false;if generation==token then attack(heavy)end end)
  end
  return
 end
 combo=heavy and 0 or(now-lastAttack<1.3 and combo%4+1 or 1);lastAttack=now
 local act=heavy and "Lourd"or "M1_"..combo
 local duration=Anim.CLIPS[act].length
 nextAttack=now+duration;generation+=1;local token=generation
 Combat.setAct(character,act)
 Tool:SetAttribute("ComboIndex",combo);Tool:SetAttribute("ComboStart",workspace:GetServerTimeNow())
 local hitTime=heavy and .55 or(combo==4 and .26 or .18)
 task.delay(hitTime,function()
  if generation==token and valid(character)and character:GetAttribute("Act")==act then damage(character,heavy and 35 or 25,heavy)end
 end)
end
Tool.Activated:Connect(function()attack(false)end)
Tool.Equipped:Connect(function()ownerCharacter=Tool.Parent end)
Tool.Unequipped:Connect(function()
 generation+=1;wantBlock=false
 if ownerCharacter then
  Combat.setBlocking(ownerCharacter,false);ownerCharacter:SetAttribute("CounterUntil",0)
  ownerCharacter:SetAttribute("Act",nil);ownerCharacter:SetAttribute("ActT",nil)
 end
 Tool:SetAttribute("ComboStart",nil)
 local trail=Tool.Handle:FindFirstChild("CombatTrail");if trail then trail.Enabled=false end
end)
Request.OnServerEvent:Connect(function(player,action,arg)
 local character=player.Character
 if Tool.Parent~=character then return end
 if action=="Block"then wantBlock=arg==true end
 if action=="Block"and arg==false then Combat.setBlocking(character,false);return end
 local now=os.clock()
 if now<nextRequest or not valid(character)then return end
 nextRequest=now+.05
 if action=="Heavy"then attack(true)
 elseif action=="Block"and arg==true and now>=nextAttack then
  if not character:GetAttribute("Blocking")then Combat.setBlocking(character,true)end
 elseif action=="Counter"and now>=nextCounter-TOLERANCE and now>=nextAttack-TOLERANCE then
  nextCounter=now+2;nextAttack=now+.7;generation+=1
  Combat.setBlocking(character,false);character:SetAttribute("CounterUntil",now+.48)
  character:SetAttribute("CounterDamage",30);Combat.setAct(character,"Contre")
 elseif action=="Dash"and now>=nextDash-TOLERANCE and typeof(arg)=="Vector3"then
  local flat=Vector3.new(arg.X,0,arg.Z);local magnitude=flat.Magnitude
  if magnitude~=magnitude or magnitude<.01 or magnitude>2 then return end
  local root=character:FindFirstChild("HumanoidRootPart");if not root or root.Anchored then return end
  local dir=flat.Unit
  nextDash=now+1.2;nextAttack=math.max(nextAttack,now+.32);generation+=1
  Combat.setBlocking(character,false)
  character:SetAttribute("IFrameUntil",now+.18)
  local f,r=dir:Dot(root.CFrame.LookVector),dir:Dot(root.CFrame.RightVector)
  Combat.setAct(character,"Esq_"..(math.abs(f)>=math.abs(r)and(f>=0 and "Avant"or"Arriere")or(r>=0 and"Droite"or"Gauche")))
  -- Le bond lui-même est joué par CombatInput : le client possède la physique de son personnage,
  -- il part donc tout de suite au lieu d'attendre l'aller-retour réseau.
 end
end)
-- Garde tenue pendant un geste : elle se lève dès que le geste est fini (la posture se récupère dans GrowCombat)
RunService.Heartbeat:Connect(function()
 if not wantBlock then return end
 local character=Tool.Parent
 if valid(character)and not character:GetAttribute("Blocking")and os.clock()>=nextAttack then Combat.setBlocking(character,true)end
end)
assert(Anim.CLIPS.M1_4.length>.26 and Anim.CLIPS.Lourd.length>.55,"Damage timing must stay inside source clips")
```


---

## 5. `ServerScriptService.GrowCombat` (ModuleScript)

StunEndT (heure serveur) ; posture récupérée pour tous ; commentaires corrigés.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -2,5 +2,5 @@
 -- Cibles = ennemis PNJ + Servants des autres joueurs (PvP), jamais dans la zone sûre.
 -- Statuts (attributs sur le modèle) : StunUntil, SlowUntil, IFrameUntil, CounterUntil (os.clock serveur), Blocking, BlockStart,
--- Posture (0–100) + PostureT. Geste affiché : Act + ActT (heure serveur), lus par StarterPlayerScripts.AnimationClient.
+-- Posture (0–100) + PostureT. Geste affiché : Act + ActT (heure serveur), lus par StarterPlayerScripts.WeaponAnimations.
 -- Règles façon VV: Ultimatum : bloquer remplit la posture (pleine = garde brisée), déviation verte (parfaite) ou orange,
 -- attaques rouges (seules la déviation parfaite et le contre marchent), attaques de zone (seule l'esquive marche).
@@ -101,4 +101,6 @@ end
 function Combat.stun(model, duration)
 	model:SetAttribute("StunUntil", math.max(model:GetAttribute("StunUntil") or 0, os.clock() + duration))
+	-- Même fin, en heure serveur partagée : le client la lit pour ne pas prédire un geste interdit
+	model:SetAttribute("StunEndT", math.max(model:GetAttribute("StunEndT") or 0, workspace:GetServerTimeNow() + duration))
 end
 
@@ -107,5 +109,5 @@ function Combat.slow(model, duration)
 end
 
--- Geste à afficher (lu par AnimationClient sur tous les clients)
+-- Geste à afficher (lu par WeaponAnimations sur tous les clients)
 function Combat.setAct(model, name)
 	model:SetAttribute("Act", name)
@@ -350,4 +352,20 @@ function Combat.targetsInLine(attacker, origin, dir, length, halfWidth)
 end
 
+-- La posture redescend pour tout le monde (joueurs, même sans arme en main, et PNJ) :
+-- une seule boucle ici plutôt qu'une par arme.
+task.spawn(function()
+	while true do
+		local dt = task.wait(0.1)
+		for _, player in Players:GetPlayers() do
+			if player.Character then
+				Combat.recoverPosture(player.Character, dt)
+			end
+		end
+		for _, enemy in CollectionService:GetTagged("Enemy") do
+			Combat.recoverPosture(enemy, dt)
+		end
+	end
+end)
+
 return Combat
 
```

### Nouveau code complet

```lua
-- Outils de combat partagés par les scripts serveur.
-- Cibles = ennemis PNJ + Servants des autres joueurs (PvP), jamais dans la zone sûre.
-- Statuts (attributs sur le modèle) : StunUntil, SlowUntil, IFrameUntil, CounterUntil (os.clock serveur), Blocking, BlockStart,
-- Posture (0–100) + PostureT. Geste affiché : Act + ActT (heure serveur), lus par StarterPlayerScripts.WeaponAnimations.
-- Règles façon VV: Ultimatum : bloquer remplit la posture (pleine = garde brisée), déviation verte (parfaite) ou orange,
-- attaques rouges (seules la déviation parfaite et le contre marchent), attaques de zone (seule l'esquive marche).
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")

local Combat = {}

local BLOCK_TAKEN = 0.2 -- en bloquant, on ne prend que 20 % des dégâts
local PERFECT_WINDOW = 0.15 -- garde levée moins de 0,15 s avant le coup = déviation parfaite (verte)
local DEFLECT_WINDOW = 0.3 -- moins de 0,3 s = déviation correcte (orange)
local GUARD_BREAK_STUN = 1.3
local POSTURE_MAX = 100
local GREEN, ORANGE, RED = Color3.fromRGB(110, 255, 140), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 80, 80)

-- Grow: the two camps lie beyond the combat strip.

function Combat.inSafeZone(position)
	return math.abs(position.Z) > 400
end

-- Pièce lumineuse temporaire qui grossit et s'efface
function Combat.fx(cframe, size, color, shape, duration, endSize)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.Material = Enum.Material.Neon
	p.Shape = shape or Enum.PartType.Block
	p.Color = color
	p.Size = size
	p.CFrame = cframe
	p.Transparency = 0.2
	p.Parent = workspace
	TweenService:Create(p, TweenInfo.new(duration), { Transparency = 1, Size = endSize or size }):Play()
	Debris:AddItem(p, duration + 0.05)
	return p
end

-- Chiffre (ou mot) qui monte et s'efface au-dessus d'une cible
function Combat.showDamage(position, amount, color)
	local anchor = Instance.new("Part")
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.new(0.2, 0.2, 0.2)
	anchor.Position = position + Vector3.new(math.random(-10, 10) / 10, 2.5, math.random(-10, 10) / 10)
	local gui = Instance.new("BillboardGui")
	gui.Size = UDim2.fromOffset(110, 36)
	gui.AlwaysOnTop = true
	gui.MaxDistance = 90
	gui.Parent = anchor
	local label = Instance.new("TextLabel")
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBlack
	label.TextScaled = true
	label.TextColor3 = color
	label.TextStrokeTransparency = 0
	label.Text = if typeof(amount) == "number" then tostring(math.floor(amount + 0.5)) else amount
	label.Parent = gui
	anchor.Parent = workspace
	TweenService:Create(anchor, TweenInfo.new(0.8), { Position = anchor.Position + Vector3.new(0, 3, 0) }):Play()
	TweenService:Create(label, TweenInfo.new(0.8), { TextTransparency = 1, TextStrokeTransparency = 1 }):Play()
	Debris:AddItem(anchor, 0.9)
end

-- Joue un son rangé dans le modèle par ViralWorker (ex. "Swing" dans l'arme, "Impact"/"Death" dans la tête).
-- On joue une copie pour que les coups rapides se superposent au lieu de se couper.
function Combat.playSound(model, name)
	local sound = model:FindFirstChild(name, true)
	if sound and sound:IsA("Sound") then
		local copy = sound:Clone()
		copy.Parent = sound.Parent
		copy:Play()
		Debris:AddItem(copy, (if copy.TimeLength > 0 then copy.TimeLength else 3) + 0.1)
	end
end

local function flash(model, color)
	local h = Instance.new("Highlight")
	h.FillColor = color or Color3.new(1, 1, 1)
	h.FillTransparency = 0.4
	h.OutlineTransparency = 1
	h.Parent = model
	Debris:AddItem(h, 0.12)
end

function Combat.isStunned(model)
	return (model:GetAttribute("StunUntil") or 0) > os.clock()
end

function Combat.stun(model, duration)
	model:SetAttribute("StunUntil", math.max(model:GetAttribute("StunUntil") or 0, os.clock() + duration))
	-- Même fin, en heure serveur partagée : le client la lit pour ne pas prédire un geste interdit
	model:SetAttribute("StunEndT", math.max(model:GetAttribute("StunEndT") or 0, workspace:GetServerTimeNow() + duration))
end

function Combat.slow(model, duration)
	model:SetAttribute("SlowUntil", os.clock() + duration)
end

-- Geste à afficher (lu par WeaponAnimations sur tous les clients)
function Combat.setAct(model, name)
	model:SetAttribute("Act", name)
	model:SetAttribute("ActT", workspace:GetServerTimeNow())
end

-- Garde levée (contour bleu visible par tous) ou baissée
function Combat.setBlocking(model, on)
	model:SetAttribute("Blocking", on)
	local guard = model:FindFirstChild("Garde")
	if on then
		model:SetAttribute("BlockStart", os.clock())
		if not guard then
			guard = Instance.new("Highlight")
			guard.Name = "Garde"
			guard.FillColor = Color3.fromRGB(120, 170, 255)
			guard.FillTransparency = 0.75
			guard.OutlineColor = Color3.fromRGB(190, 215, 255)
			guard.Parent = model
		end
	elseif guard then
		guard:Destroy()
	end
end

-- Projette la cible. Pour le Servant d'un joueur, le serveur prend la main sur sa physique un instant.
function Combat.knockback(target, velocity)
	local root = target:FindFirstChild("HumanoidRootPart")
	local hum = target:FindFirstChildOfClass("Humanoid")
	if not root or not hum or root.Anchored then
		return -- personnage immobilisé pendant sa cinématique
	end
	local owner = Players:GetPlayerFromCharacter(target)
	if owner then
		root:SetNetworkOwner(nil)
	end
	hum.PlatformStand = true -- perd l'équilibre, sinon le Humanoid annule la poussée
	root.AssemblyLinearVelocity = velocity
	task.delay(0.6, function()
		if hum.Parent then
			hum.PlatformStand = false
		end
		if owner and root:IsDescendantOf(workspace) and owner.Parent then
			root:SetNetworkOwner(owner)
		end
	end)
end

function Combat.guardBreak(model)
	model:SetAttribute("Posture", 0)
	Combat.setBlocking(model, false)
	Combat.stun(model, GUARD_BREAK_STUN)
	Combat.setAct(model, "GardeBrisee")
	local pos = model:GetPivot().Position
	Combat.showDamage(pos, "GARDE BRISÉE", Color3.fromRGB(255, 210, 90))
	Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), Color3.fromRGB(255, 220, 130), Enum.PartType.Ball, 0.35, Vector3.new(10, 10, 10))
end

-- Remplit la barre de posture ; pleine = garde brisée. Retourne true si elle vient de casser.
function Combat.addPosture(model, amount)
	local p = (model:GetAttribute("Posture") or 0) + amount
	model:SetAttribute("PostureT", os.clock())
	if p >= POSTURE_MAX then
		Combat.guardBreak(model)
		return true
	end
	model:SetAttribute("Posture", p)
	return false
end

-- La posture redescend seule après 1,5 s sans coup et sans garde levée
function Combat.recoverPosture(model, dt)
	local p = model:GetAttribute("Posture") or 0
	if p > 0 and not model:GetAttribute("Blocking") and os.clock() - (model:GetAttribute("PostureT") or 0) > 1.5 then
		model:SetAttribute("Posture", math.max(0, p - 18 * dt))
	end
end

local function isPlayerInSafeZone(model)
	return Players:GetPlayerFromCharacter(model) ~= nil and Combat.inSafeZone(model:GetPivot().Position)
end

-- Inflige des dégâts. attacker = modèle de l'attaquant (Servant d'un joueur ou ennemi PNJ).
-- opts : stun (secondes), knockback (Vector3), posture (dégâts de posture), unblockable (ni blocage ni déviation),
-- red (attaque rouge : seules la déviation parfaite et le contre marchent), aoe (attaque de zone : seule l'esquive marche)
-- Retourne "hit", "blocked", "parried", "countered", "dodged" ou nil (rien ne s'est passé)
function Combat.damageTarget(target, amount, attacker, opts)
	opts = opts or {}
	local hum = target:FindFirstChildOfClass("Humanoid")
	if target == attacker or not hum or hum.Health <= 0 or isPlayerInSafeZone(target) then
		return nil
	end
	if target:GetAttribute("NPActive") then
		-- Figé pendant sa cinématique de Noble Phantasm : intouchable (il ne peut ni bloquer ni esquiver)
		Combat.showDamage(target:GetPivot().Position, "INVULNÉRABLE", Color3.fromRGB(255, 215, 120))
		return nil
	end
	local attackerPlayer = Players:GetPlayerFromCharacter(attacker)
	local victimPlayer = Players:GetPlayerFromCharacter(target)
	if attackerPlayer and victimPlayer and isPlayerInSafeZone(attacker) then
		return nil -- pas de PvP depuis la zone sûre
	end
	local pos = target:GetPivot().Position
	local now = os.clock()
	if attackerPlayer and victimPlayer and attackerPlayer.Team == victimPlayer.Team then return nil end

	-- Esquive : invincible pendant le bond
	if (target:GetAttribute("IFrameUntil") or 0) > now then
		Combat.showDamage(pos, "ESQUIVE", Color3.fromRGB(200, 230, 255))
		return "dodged"
	end

	-- Contre (F) : répond à tout sauf aux attaques de zone, et riposte aussitôt
	if (target:GetAttribute("CounterUntil") or 0) > now and not opts.aoe then
		target:SetAttribute("CounterUntil", 0)
		target:SetAttribute("Countered", true)
		Combat.setAct(target, "ContreFrappe")
		Combat.stun(attacker, 1)
		Combat.setAct(attacker, "Touche")
		flash(attacker, RED)
		Combat.showDamage(pos, "CONTRE !", RED)
		Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), RED, Enum.PartType.Ball, 0.3, Vector3.new(11, 11, 11))
		Combat.addPosture(attacker, 45)
		Combat.damageTarget(attacker, target:GetAttribute("CounterDamage") or 30, target, { unblockable = true, posture = 0 })
		return "countered"
	end

	local guardBroken = false
	if target:GetAttribute("Blocking") and not opts.unblockable and not opts.aoe then
		local since = now - (target:GetAttribute("BlockStart") or 0)
		if since <= PERFECT_WINDOW then
			-- Déviation parfaite (verte) : rien ne passe, l'attaquant chancelle et perd de la posture
			Combat.stun(attacker, 0.8)
			Combat.setAct(attacker, "Touche")
			Combat.addPosture(attacker, 30)
			Combat.setAct(target, "Deviation")
			flash(attacker, GREEN)
			Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), GREEN, Enum.PartType.Ball, 0.3, Vector3.new(9, 9, 9))
			Combat.showDamage(pos, "DÉVIATION PARFAITE", GREEN)
			return "parried"
		elseif since <= DEFLECT_WINDOW and not opts.red then
			-- Déviation correcte (orange) : rien ne passe, petit déséquilibre
			Combat.stun(attacker, 0.35)
			Combat.addPosture(attacker, 12)
			Combat.addPosture(target, 8)
			Combat.setAct(target, "Deviation")
			Combat.fx(CFrame.new(pos), Vector3.new(2, 2, 2), ORANGE, Enum.PartType.Ball, 0.25, Vector3.new(7, 7, 7))
			Combat.showDamage(pos, "DÉVIATION", ORANGE)
			return "parried"
		elseif not opts.red then
			-- Blocage : 20 % des dégâts, la posture se remplit
			local blockedDamage = amount * BLOCK_TAKEN
			hum:TakeDamage(blockedDamage)
			Combat.showDamage(pos, amount * BLOCK_TAKEN, Color3.fromRGB(170, 170, 190))
			if not Combat.addPosture(target, opts.posture or amount * 0.8) then
				return "blocked"
			end
			amount -= blockedDamage
			guardBroken = true -- ne pas compter deux fois les dégâts déjà absorbés
		else
			Combat.guardBreak(target) -- une attaque rouge ne se bloque pas
			guardBroken = true
		end
	end

	hum:TakeDamage(amount)
	if attackerPlayer then
		target:SetAttribute("LastHitBy", attackerPlayer.UserId)
	end
	flash(target)
	Combat.playSound(target, "Impact")
	Combat.showDamage(pos, amount, if victimPlayer then Color3.fromRGB(255, 80, 80) else Color3.fromRGB(255, 230, 120))
	if opts.stun then
		Combat.stun(target, opts.stun)
	end
	if not guardBroken and not Combat.addPosture(target, opts.posture or 6) then
		Combat.setAct(target, if opts.knockback then "Projete" else "Touche")
	end
	if opts.knockback then
		Combat.knockback(target, opts.knockback)
	end
	return "hit"
end

-- Toutes les cibles vivantes pour cet attaquant : ennemis PNJ + Servants des autres joueurs hors zone sûre
function Combat.livingTargets(attacker)
	local list = {}
	for _, e in CollectionService:GetTagged("Enemy") do
		local hum = e:FindFirstChildOfClass("Humanoid")
		if e ~= attacker and hum and hum.Health > 0 then
			table.insert(list, e)
		end
	end
	for _, player in Players:GetPlayers() do
		local c = player.Character
		local hum = c and c:FindFirstChildOfClass("Humanoid")
		if c and c ~= attacker and c.Parent and hum and hum.Health > 0 and not Combat.inSafeZone(c:GetPivot().Position) then
			table.insert(list, c)
		end
	end
	return list
end

-- Cibles devant `origin` dans la direction `dir` (aplatie), de la plus proche à la plus loin.
-- minDot : 1 = droit devant seulement, 0 = demi-cercle, -2 = tout autour
function Combat.targetsInCone(attacker, origin, dir, range, minDot)
	local hits = {}
	for _, t in Combat.livingTargets(attacker) do
		local offset = t:GetPivot().Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local dist = flat.Magnitude
		if dist <= range and (dist < 3 or flat.Unit:Dot(dir) >= minDot) then
			table.insert(hits, { target = t, dist = dist })
		end
	end
	table.sort(hits, function(a, b)
		return a.dist < b.dist
	end)
	local out = {}
	for _, h in hits do
		table.insert(out, h.target)
	end
	return out
end

function Combat.targetsInRadius(attacker, center, radius)
	return Combat.targetsInCone(attacker, center, Vector3.xAxis, radius, -2)
end

-- Cibles dans un rectangle qui part de `origin` vers `dir`
function Combat.targetsInLine(attacker, origin, dir, length, halfWidth)
	local out = {}
	for _, t in Combat.livingTargets(attacker) do
		local offset = t:GetPivot().Position - origin
		local flat = Vector3.new(offset.X, 0, offset.Z)
		local along = flat:Dot(dir)
		if along >= -1 and along <= length and (flat - dir * along).Magnitude <= halfWidth then
			table.insert(out, t)
		end
	end
	return out
end

-- La posture redescend pour tout le monde (joueurs, même sans arme en main, et PNJ) :
-- une seule boucle ici plutôt qu'une par arme.
task.spawn(function()
	while true do
		local dt = task.wait(0.1)
		for _, player in Players:GetPlayers() do
			if player.Character then
				Combat.recoverPosture(player.Character, dt)
			end
		end
		for _, enemy in CollectionService:GetTagged("Enemy") do
			Combat.recoverPosture(enemy, dt)
		end
	end
end)

return Combat
```


---

## 6. `StarterPack.Arc.BowServer` (Script)

Flèches via Combat.damageTarget (pas de tir allié, pas de dégâts dans les camps) ; flèche nettoyée.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -4,4 +4,5 @@ local RunService=game:GetService("RunService")
 local Players=game:GetService("Players")
 local Debris=game:GetService("Debris")
+local Combat=require(game.ServerScriptService:WaitForChild("GrowCombat"))
 local lastShot=-math.huge
 local lastDraw=-math.huge
@@ -49,4 +50,5 @@ request.OnServerEvent:Connect(function(player,action,direction,origin)
  local velocity=direction.Unit*90
  arrow.CFrame=CFrame.lookAt(position,position+velocity);arrow.Parent=workspace.Projectiles
+ Debris:AddItem(arrow,6) -- filet : si le joueur meurt, ce script disparaît avec l'arc et ne nettoierait plus la flèche
  local tip=Instance.new("Part");tip.Name="Pointe";tip.Size=Vector3.new(.18,.18,.35)
  tip.Material=Enum.Material.Metal;tip.Color=Color3.fromRGB(185,192,198)
@@ -67,8 +69,11 @@ request.OnServerEvent:Connect(function(player,action,direction,origin)
    local model=hit.Instance:FindFirstAncestorOfClass("Model")
    local target=model and model:FindFirstChildOfClass("Humanoid")
-   if target and target.Health>0 then target:TakeDamage(15)end
+   -- Mêmes règles que l'épée : pas de tir allié, personne n'est touché dans un camp, esquive et garde comptent
+   if target and target.Health>0 then Combat.damageTarget(model,15,character)end
    local impact=Instance.new("Part");impact.Transparency=1;impact.Anchored=true
    impact.CanCollide=false;impact.CanTouch=false;impact.CanQuery=false;impact.Position=hit.Position;impact.Parent=workspace.Projectiles
-   local s=tool.BowHandle["Arrow Hit"]:Clone();s.Parent=impact;s:Play();Debris:AddItem(impact,2)
+   local hitSound=tool:FindFirstChild("BowHandle")and tool.BowHandle:FindFirstChild("Arrow Hit")
+   if hitSound then local s=hitSound:Clone();s.Parent=impact;s:Play()end
+   Debris:AddItem(impact,2)
    stop();return
   end
```

### Nouveau code complet

```lua
local tool=script.Parent
local request=tool:WaitForChild("Request")
local RunService=game:GetService("RunService")
local Players=game:GetService("Players")
local Debris=game:GetService("Debris")
local Combat=require(game.ServerScriptService:WaitForChild("GrowCombat"))
local lastShot=-math.huge
local lastDraw=-math.huge
local owner
local function finite(v)
 return typeof(v)=="Vector3" and v.X==v.X and v.Y==v.Y and v.Z==v.Z and v.Magnitude<1e6 and v.Magnitude>.001
end
tool.Equipped:Connect(function()
 owner=Players:GetPlayerFromCharacter(tool.Parent)
 local hand=tool.Parent:FindFirstChild("LeftHand")
 if not hand then return end
 local old=tool.BowHandle:FindFirstChild("BowGrip");if old then old:Destroy()end
 local cf=CFrame.new(0,-.15,0)*CFrame.Angles(-math.pi/2,0,0)*CFrame.Angles(0,math.pi/2,0)
 tool.BowHandle.CFrame=hand.CFrame*cf
 local grip=Instance.new("Weld");grip.Name="BowGrip";grip.Part0=hand;grip.Part1=tool.BowHandle;grip.C0=cf;grip.Parent=tool.BowHandle
end)
tool.Unequipped:Connect(function()
 if owner and owner.Character then owner.Character:SetAttribute("BowAiming",false)end
 tool:SetAttribute("Aiming",false)
 tool:SetAttribute("DrawUntil",nil)
 local grip=tool.BowHandle:FindFirstChild("BowGrip");if grip then grip:Destroy()end
end)
request.OnServerEvent:Connect(function(player,action,direction,origin)
 local character=player.Character
 local humanoid=character and character:FindFirstChildOfClass("Humanoid")
 local root=character and character:FindFirstChild("HumanoidRootPart")
 if tool.Parent~=character or not humanoid or humanoid.Health<=0 or not root then return end
 if action=="Aim" and typeof(direction)=="boolean" then
  character:SetAttribute("BowAiming",direction);tool:SetAttribute("Aiming",direction)
  return
 end
 if action=="Draw" and os.clock()-lastDraw>=.65 then
  lastDraw=os.clock();tool:SetAttribute("DrawUntil",workspace:GetServerTimeNow()+.3);return
 end
 if action~="Shoot" or not finite(direction) or os.clock()-lastShot<.65 then return end
 if not finite(origin) or (origin-root.Position).Magnitude>6 then return end
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={character,workspace.Projectiles}
 if workspace:Raycast(root.Position,origin-root.Position,params)then return end
 lastShot=os.clock();tool:SetAttribute("ShotAt",workspace:GetServerTimeNow())
 local arrow=Instance.new("Part");arrow.Name="Fleche";arrow.Size=Vector3.new(.09,.09,2.4)
 arrow.Color=Color3.fromRGB(123,84,43);arrow.Material=Enum.Material.Wood
 arrow.Anchored=true;arrow.CanCollide=false;arrow.CanTouch=false;arrow.CanQuery=false
 local position=origin
 local velocity=direction.Unit*90
 arrow.CFrame=CFrame.lookAt(position,position+velocity);arrow.Parent=workspace.Projectiles
 Debris:AddItem(arrow,6) -- filet : si le joueur meurt, ce script disparaît avec l'arc et ne nettoierait plus la flèche
 local tip=Instance.new("Part");tip.Name="Pointe";tip.Size=Vector3.new(.18,.18,.35)
 tip.Material=Enum.Material.Metal;tip.Color=Color3.fromRGB(185,192,198)
 tip.Anchored=true;tip.CanCollide=false;tip.CanTouch=false;tip.CanQuery=false;tip.CFrame=arrow.CFrame*CFrame.new(0,0,-1.35);tip.Parent=arrow
 local sound=tool.BowHandle:FindFirstChild("Bow Release");if sound then sound:Play()end
 local age=0
 local connection
 local function stop()
  connection:Disconnect();arrow:Destroy()
 end
 connection=RunService.Heartbeat:Connect(function(dt)
  age+=dt
  if age>5 or not arrow.Parent then stop();return end
  if age>1 then velocity+=Vector3.new(0,-workspace.Gravity*.35,0)*dt end
  local nextPosition=position+velocity*dt
  local hit=workspace:Raycast(position,nextPosition-position,params)
  if hit then
   local model=hit.Instance:FindFirstAncestorOfClass("Model")
   local target=model and model:FindFirstChildOfClass("Humanoid")
   -- Mêmes règles que l'épée : pas de tir allié, personne n'est touché dans un camp, esquive et garde comptent
   if target and target.Health>0 then Combat.damageTarget(model,15,character)end
   local impact=Instance.new("Part");impact.Transparency=1;impact.Anchored=true
   impact.CanCollide=false;impact.CanTouch=false;impact.CanQuery=false;impact.Position=hit.Position;impact.Parent=workspace.Projectiles
   local hitSound=tool:FindFirstChild("BowHandle")and tool.BowHandle:FindFirstChild("Arrow Hit")
   if hitSound then local s=hitSound:Clone();s.Parent=impact;s:Play()end
   Debris:AddItem(impact,2)
   stop();return
  end
  position=nextPosition;arrow.CFrame=CFrame.lookAt(position,position+velocity)
  tip.CFrame=arrow.CFrame*CFrame.new(0,0,-1.35)
 end)
end)
```


---

## 7. `StarterPlayer.StarterPlayerScripts.BodyMotion` (LocalScript)

Retour en douceur en sortant une arme ; s'adapte à l'apparence de l'avatar.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -22,19 +22,41 @@ local TORSO_SHARE = 0.3 -- part de la rotation vers la caméra prise par le bust
 local SMOOTH = 10
 
-local rigs = {} -- [personnage] = { waist = réglage, neck = réglage } ; réglage = { obj, prop, base }
+local rigs = {} -- [personnage] = { waist = réglage, neck = réglage } ; réglage = { joint, obj, prop, base, last }
 
 -- Ce qu'on fait tourner pour une articulation : le C0 d'un Motor6D, ou le CFrame de l'Attachment0 d'une AnimationConstraint
 local function offsetOf(joint)
 	if joint and joint:IsA("Motor6D") then
-		return { obj = joint, prop = "C0", base = joint.C0 }
+		return { joint = joint, obj = joint, prop = "C0", base = joint.C0 }
 	elseif joint and joint:IsA("AnimationConstraint") and joint.Attachment0 then
-		return { obj = joint.Attachment0, prop = "CFrame", base = joint.Attachment0.CFrame }
+		return { joint = joint, obj = joint.Attachment0, prop = "CFrame", base = joint.Attachment0.CFrame }
 	end
 	return nil
 end
 
+-- L'apparence du joueur est appliquée par le serveur APRÈS l'apparition (R15Characters) : elle peut remplacer
+-- les articulations ou changer leur position de repos. On repart alors des nouvelles.
+local function intact(rig, character)
+	for _, o in { rig.waist, rig.neck } do
+		if not o.joint:IsDescendantOf(character) or (o.prop == "CFrame" and o.joint.Attachment0 ~= o.obj) then
+			return false
+		end
+	end
+	return true
+end
+
+-- Tourne l'articulation vers base * rotation, en douceur. Si quelqu'un d'autre a changé sa valeur
+-- depuis notre dernier passage (nouvelle taille d'avatar…), cette valeur devient la nouvelle base.
+local function drive(o, rotation, alpha)
+	local current = o.obj[o.prop]
+	if o.last and not current:FuzzyEq(o.last, 1e-4) then
+		o.base = current
+	end
+	o.last = current:Lerp(o.base * rotation, alpha)
+	o.obj[o.prop] = o.last
+end
+
 local function rigOf(character)
 	local rig = rigs[character]
-	if rig then
+	if rig and intact(rig, character) then
 		return rig
 	end
@@ -91,14 +113,13 @@ RunService.RenderStepped:Connect(function(dt)
 			local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) * 0.6, -HEAD_PITCH_MAX, HEAD_PITCH_MAX) * facing
 
-			local w, n = rig.waist, rig.neck
-			local tool=character:FindFirstChildOfClass("Tool")
-			if tool and (tool.Name=="EpeeTest" or tool.Name=="Arc") then
-				w.obj[w.prop]=w.base;n.obj[n.prop]=n.base
+			-- Arme en main : WeaponAnimations pilote le haut du corps, on revient en douceur à la position de repos
+			local tool = character:FindFirstChildOfClass("Tool")
+			if tool and (tool.Name == "EpeeTest" or tool.Name == "Arc") then
+				drive(rig.waist, CFrame.identity, alpha)
+				drive(rig.neck, CFrame.identity, alpha)
 				continue
 			end
-			local waistGoal = w.base * CFrame.Angles(pitchLean + pitch * TORSO_SHARE, yaw * TORSO_SHARE, roll)
-			local neckGoal = n.base * CFrame.Angles(pitch * (1 - TORSO_SHARE), yaw * (1 - TORSO_SHARE), 0)
-			w.obj[w.prop] = w.obj[w.prop]:Lerp(waistGoal, alpha)
-			n.obj[n.prop] = n.obj[n.prop]:Lerp(neckGoal, alpha)
+			drive(rig.waist, CFrame.Angles(pitchLean + pitch * TORSO_SHARE, yaw * TORSO_SHARE, roll), alpha)
+			drive(rig.neck, CFrame.Angles(pitch * (1 - TORSO_SHARE), yaw * (1 - TORSO_SHARE), 0), alpha)
 		end
 	end
```

### Nouveau code complet

```lua
-- Mouvement du corps (idée du système « Dynamic Animations », refait pour R15) :
-- le haut du corps penche selon la vitesse (plus en sprint) et dans les virages,
-- la tête et le buste suivent la caméra. Anime TOUS les personnages R15 visibles :
-- le regard des autres arrive par l'attribut "Regard" de leur personnage (posé par MovementService).
-- Ne touche qu'au décalage de Waist et Neck (C0 d'un Motor6D, ou Attachment0.CFrame d'une AnimationConstraint,
-- le nouveau type d'articulation des avatars) : les animations (Transform) continuent de jouer par-dessus.
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local lookRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Regard")

local LEAN_FORWARD = math.rad(10) -- penché vers l'avant à vitesse 16 (proportionnel : plus en sprint)
local LEAN_MAX = math.rad(20)
local LEAN_SIDE = math.rad(8) -- penché en se déplaçant sur le côté
local BANK = 0.03 -- penché dans les virages (vitesse de rotation × vitesse)
local BANK_MAX = math.rad(15)
local HEAD_YAW_MAX, HEAD_PITCH_MAX = math.rad(70), math.rad(40)
local TORSO_SHARE = 0.3 -- part de la rotation vers la caméra prise par le buste (le reste par la tête)
local SMOOTH = 10

local rigs = {} -- [personnage] = { waist = réglage, neck = réglage } ; réglage = { joint, obj, prop, base, last }

-- Ce qu'on fait tourner pour une articulation : le C0 d'un Motor6D, ou le CFrame de l'Attachment0 d'une AnimationConstraint
local function offsetOf(joint)
	if joint and joint:IsA("Motor6D") then
		return { joint = joint, obj = joint, prop = "C0", base = joint.C0 }
	elseif joint and joint:IsA("AnimationConstraint") and joint.Attachment0 then
		return { joint = joint, obj = joint.Attachment0, prop = "CFrame", base = joint.Attachment0.CFrame }
	end
	return nil
end

-- L'apparence du joueur est appliquée par le serveur APRÈS l'apparition (R15Characters) : elle peut remplacer
-- les articulations ou changer leur position de repos. On repart alors des nouvelles.
local function intact(rig, character)
	for _, o in { rig.waist, rig.neck } do
		if not o.joint:IsDescendantOf(character) or (o.prop == "CFrame" and o.joint.Attachment0 ~= o.obj) then
			return false
		end
	end
	return true
end

-- Tourne l'articulation vers base * rotation, en douceur. Si quelqu'un d'autre a changé sa valeur
-- depuis notre dernier passage (nouvelle taille d'avatar…), cette valeur devient la nouvelle base.
local function drive(o, rotation, alpha)
	local current = o.obj[o.prop]
	if o.last and not current:FuzzyEq(o.last, 1e-4) then
		o.base = current
	end
	o.last = current:Lerp(o.base * rotation, alpha)
	o.obj[o.prop] = o.last
end

local function rigOf(character)
	local rig = rigs[character]
	if rig and intact(rig, character) then
		return rig
	end
	local upper = character:FindFirstChild("UpperTorso")
	local head = character:FindFirstChild("Head")
	local waist = offsetOf(upper and upper:FindFirstChild("Waist"))
	local neck = offsetOf(head and head:FindFirstChild("Neck"))
	if not (waist and neck) then
		return nil -- pas un R15 complet (ou pas encore chargé)
	end
	rig = { waist = waist, neck = neck }
	rigs[character] = rig
	return rig
end

local lastSent, lastLook = 0, Vector3.zero

RunService.RenderStepped:Connect(function(dt)
	local alpha = 1 - math.exp(-SMOOTH * dt)
	for character in pairs(rigs) do
		if not character.Parent then
			rigs[character] = nil
		end
	end

	for _, other in ipairs(Players:GetPlayers()) do
		local character = other.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local rig = root and humanoid and humanoid.Health > 0 and rigOf(character)
		if rig then
			local look
			if other == player then
				look = root.CFrame:VectorToObjectSpace(camera.CFrame.LookVector)
				local now = os.clock()
				if now - lastSent > 0.15 and (look - lastLook).Magnitude > 0.05 then
					lastSent, lastLook = now, look
					lookRemote:FireServer(look)
				end
			else
				look = character:GetAttribute("Regard") or Vector3.new(0, 0, -1)
			end

			-- Penché : vers l'avant selon la vitesse, sur le côté selon le pas de côté et les virages
			local vel = root.CFrame:VectorToObjectSpace(root.AssemblyLinearVelocity)
			local flatSpeed = Vector3.new(vel.X, 0, vel.Z).Magnitude
			local pitchLean = math.clamp((vel.Z / 16) * LEAN_FORWARD, -LEAN_MAX, LEAN_MAX)
			local roll = math.clamp(root.AssemblyAngularVelocity.Y * (flatSpeed / 16) * BANK - (vel.X / 16) * LEAN_SIDE, -BANK_MAX, BANK_MAX)

			-- Regard : la tête (et un peu le buste) tourne vers où regarde la caméra,
			-- sauf si la caméra fait face au personnage (on ne se dévisse pas le cou)
			local facing = math.clamp((-look.Z + 0.3) / 0.6, 0, 1)
			local yaw = math.clamp(math.atan2(-look.X, -look.Z), -HEAD_YAW_MAX, HEAD_YAW_MAX) * facing
			local pitch = math.clamp(math.asin(math.clamp(look.Y, -1, 1)) * 0.6, -HEAD_PITCH_MAX, HEAD_PITCH_MAX) * facing

			-- Arme en main : WeaponAnimations pilote le haut du corps, on revient en douceur à la position de repos
			local tool = character:FindFirstChildOfClass("Tool")
			if tool and (tool.Name == "EpeeTest" or tool.Name == "Arc") then
				drive(rig.waist, CFrame.identity, alpha)
				drive(rig.neck, CFrame.identity, alpha)
				continue
			end
			drive(rig.waist, CFrame.Angles(pitchLean + pitch * TORSO_SHARE, yaw * TORSO_SHARE, roll), alpha)
			drive(rig.neck, CFrame.Angles(pitch * (1 - TORSO_SHARE), yaw * (1 - TORSO_SHARE), 0), alpha)
		end
	end
end)
```


---

## 8. `StarterPlayer.StarterPlayerScripts.CameraLock` (LocalScript)

Ne force plus AutoRotate à chaque image (tremblement en visant à l'arc).

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -11,4 +11,5 @@ local TOGGLE_KEYS = { [Enum.KeyCode.LeftAlt] = true, [Enum.KeyCode.RightAlt] = t
 
 local locked = false
+local wasActive = false
 
 UserInputService.InputBegan:Connect(function(input, gameProcessed)
@@ -25,14 +26,20 @@ RunService:BindToRenderStep("CameraLock", Enum.RenderPriority.Camera.Value + 1,
 
 	if not active then
-		if humanoid then
-			humanoid.AutoRotate = true
-			humanoid.CameraOffset = Vector3.zero
-		end
-		if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
-			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
+		-- On ne rend la main qu'une fois, au déverrouillage : sinon on écraserait chaque image
+		-- l'AutoRotate coupé par d'autres scripts (visée à l'arc) et le personnage tremblerait.
+		if wasActive then
+			wasActive = false
+			if humanoid then
+				humanoid.AutoRotate = true
+				humanoid.CameraOffset = Vector3.zero
+			end
+			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
+				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
+			end
 		end
 		return
 	end
 
+	wasActive = true
 	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
 	humanoid.AutoRotate = false
```

### Nouveau code complet

```lua
-- Verrouillage de caméra (comme le « shift lock », mais sur Alt et pour tous les joueurs, sans réglage Roblox) :
-- souris au centre, vue par-dessus l'épaule, le personnage regarde où vise la caméra.
-- Alt : verrouille / déverrouille. Repris du jeu Graal (D:\ROBLOX_COMMUN\code_graal\CameraLock.luau).
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local SHOULDER_OFFSET = Vector3.new(1.75, 0.6, 0)
local TOGGLE_KEYS = { [Enum.KeyCode.LeftAlt] = true, [Enum.KeyCode.RightAlt] = true }

local locked = false
local wasActive = false

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if not gameProcessed and TOGGLE_KEYS[input.KeyCode] then
		locked = not locked
	end
end)

RunService:BindToRenderStep("CameraLock", Enum.RenderPriority.Camera.Value + 1, function()
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local active = locked and humanoid and root and humanoid.Health > 0 and not humanoid.PlatformStand

	if not active then
		-- On ne rend la main qu'une fois, au déverrouillage : sinon on écraserait chaque image
		-- l'AutoRotate coupé par d'autres scripts (visée à l'arc) et le personnage tremblerait.
		if wasActive then
			wasActive = false
			if humanoid then
				humanoid.AutoRotate = true
				humanoid.CameraOffset = Vector3.zero
			end
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
				UserInputService.MouseBehavior = Enum.MouseBehavior.Default
			end
		end
		return
	end

	wasActive = true
	UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
	humanoid.AutoRotate = false
	humanoid.CameraOffset = SHOULDER_OFFSET
	local look = workspace.CurrentCamera.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude > 0.01 then
		root.CFrame = CFrame.lookAt(root.Position, root.Position + flat)
	end
end)
```


---

## 9. `ServerScriptService.R15Characters` (Script)

Animations de l'avatar mises à 0 (gardent AnimationDefaults) ; apparence lue une fois.

### Différences (`-` = ancien, `+` = nouveau)

```diff
@@ -1,16 +1,32 @@
 -- StarterCharacter fixes the rig to R15; each player keeps their own avatar appearance.
 local Players=game:GetService("Players")
+-- Animations de l'avatar laissées de côté : celles par défaut (AnimationDefaults) restent en place,
+-- sinon l'apparence appliquée après coup ramènerait un idle privé qui ne se charge pas.
+local AVATAR_ANIMATIONS={"ClimbAnimation","FallAnimation","IdleAnimation","JumpAnimation","MoodAnimation","RunAnimation","SwimAnimation","WalkAnimation"}
+local descriptions={} -- apparence lue une seule fois par joueur (appel web), réutilisée à chaque réapparition
+local function descriptionOf(player)
+ if not descriptions[player]then
+  local description=Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
+  for _,name in AVATAR_ANIMATIONS do description[name]=0 end
+  descriptions[player]=description
+ end
+ return descriptions[player]:Clone()
+end
 local function watch(player)
  player.CharacterAdded:Connect(function(character)
   local humanoid=character:WaitForChild("Humanoid")
   assert(humanoid.RigType==Enum.HumanoidRigType.R15,"Grow requires R15")
-  local ok,description=pcall(function()return Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)end)
-  if ok and player.Character==character then
+  local ok,description=pcall(descriptionOf,player)
+  if not ok then warn("Apparence indisponible; personnage R15 standard conservé");return end
+  if player.Character==character then
    local applied,err=pcall(function()humanoid:ApplyDescriptionAsync(description)end)
-   description:Destroy()
    if not applied then warn("Apparence R15 : "..tostring(err))end
-  elseif not ok then warn("Apparence indisponible; personnage R15 standard conservé")end
+  end
+  description:Destroy()
  end)
 end
 Players.PlayerAdded:Connect(watch)
 for _,p in Players:GetPlayers()do watch(p)end
+Players.PlayerRemoving:Connect(function(player)
+ if descriptions[player]then descriptions[player]:Destroy();descriptions[player]=nil end
+end)
```

### Nouveau code complet

```lua
-- StarterCharacter fixes the rig to R15; each player keeps their own avatar appearance.
local Players=game:GetService("Players")
-- Animations de l'avatar laissées de côté : celles par défaut (AnimationDefaults) restent en place,
-- sinon l'apparence appliquée après coup ramènerait un idle privé qui ne se charge pas.
local AVATAR_ANIMATIONS={"ClimbAnimation","FallAnimation","IdleAnimation","JumpAnimation","MoodAnimation","RunAnimation","SwimAnimation","WalkAnimation"}
local descriptions={} -- apparence lue une seule fois par joueur (appel web), réutilisée à chaque réapparition
local function descriptionOf(player)
 if not descriptions[player]then
  local description=Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
  for _,name in AVATAR_ANIMATIONS do description[name]=0 end
  descriptions[player]=description
 end
 return descriptions[player]:Clone()
end
local function watch(player)
 player.CharacterAdded:Connect(function(character)
  local humanoid=character:WaitForChild("Humanoid")
  assert(humanoid.RigType==Enum.HumanoidRigType.R15,"Grow requires R15")
  local ok,description=pcall(descriptionOf,player)
  if not ok then warn("Apparence indisponible; personnage R15 standard conservé");return end
  if player.Character==character then
   local applied,err=pcall(function()humanoid:ApplyDescriptionAsync(description)end)
   if not applied then warn("Apparence R15 : "..tostring(err))end
  end
  description:Destroy()
 end)
end
Players.PlayerAdded:Connect(watch)
for _,p in Players:GetPlayers()do watch(p)end
Players.PlayerRemoving:Connect(function(player)
 if descriptions[player]then descriptions[player]:Destroy();descriptions[player]=nil end
end)
```
