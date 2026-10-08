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
