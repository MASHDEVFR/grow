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
 if not valid(character)or now<nextAttack or character:GetAttribute("Blocking")then return end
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
 generation+=1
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
 if action=="Block"and arg==false then Combat.setBlocking(character,false);return end
 local now=os.clock()
 if now<nextRequest or not valid(character)then return end
 nextRequest=now+.05
 if action=="Heavy"then attack(true)
 elseif action=="Block"and arg==true and now>=nextAttack then
  if not character:GetAttribute("Blocking")then Combat.setBlocking(character,true)end
 elseif action=="Counter"and now>=nextCounter and now>=nextAttack then
  nextCounter=now+2;nextAttack=now+.7;generation+=1
  Combat.setBlocking(character,false);character:SetAttribute("CounterUntil",now+.48)
  character:SetAttribute("CounterDamage",30);Combat.setAct(character,"Contre")
 elseif action=="Dash"and now>=nextDash and typeof(arg)=="Vector3"then
  local flat=Vector3.new(arg.X,0,arg.Z);local magnitude=flat.Magnitude
  if magnitude~=magnitude or magnitude<.01 or magnitude>2 then return end
  local root=character:FindFirstChild("HumanoidRootPart");if not root or root.Anchored then return end
  local dir=flat.Unit
  nextDash=now+1.2;nextAttack=math.max(nextAttack,now+.32);generation+=1
  Combat.setBlocking(character,false)
  character:SetAttribute("IFrameUntil",now+.18)
  local f,r=dir:Dot(root.CFrame.LookVector),dir:Dot(root.CFrame.RightVector)
  Combat.setAct(character,"Esq_"..(math.abs(f)>=math.abs(r)and(f>=0 and "Avant"or"Arriere")or(r>=0 and"Droite"or"Gauche")))
  local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude;params.FilterDescendantsInstances={character}
  local wall=workspace:Raycast(root.Position,dir*14,params)
  local speed=wall and math.max(0,(wall.Distance-2)/.18)or 75
  local attachment=Instance.new("Attachment");attachment.Parent=root
  local velocity=Instance.new("LinearVelocity");velocity.Attachment0=attachment
  velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
  velocity.PrimaryTangentAxis=Vector3.xAxis;velocity.SecondaryTangentAxis=Vector3.zAxis
  velocity.PlaneVelocity=Vector2.new(dir.X,dir.Z)*speed;velocity.MaxForce=100000;velocity.Parent=root
  task.delay(.18,function()
   velocity:Destroy();attachment:Destroy()
   if root.Parent then local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)end
  end)
 end
end)
local tickTime=0
RunService.Heartbeat:Connect(function(dt)
 tickTime+=dt;if tickTime<.1 then return end;local step=tickTime;tickTime=0
 local character=Tool.Parent
 if character:FindFirstChildOfClass("Humanoid")then Combat.recoverPosture(character,step)end
end)
assert(Anim.CLIPS.M1_4.length>.26 and Anim.CLIPS.Lourd.length>.55,"Damage timing must stay inside source clips")

