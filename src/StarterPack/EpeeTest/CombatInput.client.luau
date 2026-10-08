local Tool=script.Parent
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local Anim=require(game.ReplicatedStorage:WaitForChild("ServantAnimations"))
local Request=Tool:WaitForChild("CombatRequest")
-- Prédiction : le joueur voit son propre geste tout de suite, sans attendre l'aller-retour réseau.
-- Même calendrier que EpeeCombatServer, qui reste seul juge des dégâts ; WeaponAnimations joue la prédiction.
local BUFFER=.15
local DASH_TIME,DASH_SPEED,DASH_REACH=.18,75,14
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
 local params=RaycastParams.new();params.FilterType=Enum.RaycastFilterType.Exclude
 params.FilterDescendantsInstances={c};params.RespectCanCollide=true -- buissons et volumes invisibles n'arrêtent pas le bond
 local wall=workspace:Raycast(root.Position,dir*DASH_REACH,params)
 local speed=wall and math.max(0,(wall.Distance-2)/DASH_TIME)or DASH_SPEED
 local attachment=Instance.new("Attachment");attachment.Parent=root
 local velocity=Instance.new("LinearVelocity");velocity.Attachment0=attachment
 velocity.VelocityConstraintMode=Enum.VelocityConstraintMode.Plane
 velocity.PrimaryTangentAxis=Vector3.xAxis;velocity.SecondaryTangentAxis=Vector3.zAxis
 velocity.PlaneVelocity=Vector2.new(dir.X,dir.Z)*speed;velocity.MaxForce=100000;velocity.Parent=root
 task.delay(DASH_TIME,function()
  velocity:Destroy();attachment:Destroy()
  if root.Parent then local v=root.AssemblyLinearVelocity;root.AssemblyLinearVelocity=Vector3.new(0,v.Y,0)end
 end)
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
