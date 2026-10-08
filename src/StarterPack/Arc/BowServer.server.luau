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
