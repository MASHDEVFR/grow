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

