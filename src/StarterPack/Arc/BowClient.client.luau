local tool=script.Parent
local request=tool:WaitForChild("Request")
local CAS=game:GetService("ContextActionService")
local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local equipped=false
local aiming=false
local savedFov
local savedAutoRotate
local humanoid
local mouse
local nextShot=0
local fovTween
local aimConnection
local deathConnection
local function setAim(value)
 aiming=value;request:FireServer("Aim",value)
 if humanoid then if value then humanoid.AutoRotate=false else humanoid.AutoRotate=savedAutoRotate end end
 local camera=workspace.CurrentCamera
 if camera and savedFov then
  if fovTween then fovTween:Cancel()end
  fovTween=TweenService:Create(camera,TweenInfo.new(.16),{FieldOfView=value and 50 or savedFov});fovTween:Play()
 end
end
local function face(direction)
 local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
 local flat=Vector3.new(direction.X,0,direction.Z)
 if root and flat.Magnitude>.01 then root.CFrame=CFrame.lookAt(root.Position,root.Position+flat)end
end
local function cleanup()
 if equipped then setAim(false)end
 equipped=false;CAS:UnbindAction("ViserArc")
 if aimConnection then aimConnection:Disconnect();aimConnection=nil end
 if deathConnection then deathConnection:Disconnect();deathConnection=nil end
end
tool.Equipped:Connect(function(m)
 mouse=m;equipped=true;savedFov=workspace.CurrentCamera.FieldOfView
 humanoid=player.Character:FindFirstChildOfClass("Humanoid")
 savedAutoRotate=humanoid.AutoRotate
 deathConnection=humanoid.Died:Connect(cleanup)
 aimConnection=RunService.RenderStepped:Connect(function()
  if aiming and workspace.CurrentCamera.CameraType~=Enum.CameraType.Scriptable then face(workspace.CurrentCamera.CFrame.LookVector)end
 end)
 CAS:BindAction("ViserArc",function(_,state,input)
  if state==Enum.UserInputState.Begin then
   if input.UserInputType==Enum.UserInputType.Touch then setAim(not aiming)else setAim(true)end
  elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then
   if input.UserInputType~=Enum.UserInputType.Touch then setAim(false)end
  end
  return Enum.ContextActionResult.Sink
 end,true,Enum.UserInputType.MouseButton2,Enum.KeyCode.ButtonL2)
 CAS:SetTitle("ViserArc","Viser")
end)
tool.Activated:Connect(function()
 if not equipped or os.clock()<nextShot then return end
 nextShot=os.clock()+.7
 local target=mouse and mouse.Hit.Position or workspace.CurrentCamera.CFrame.Position+workspace.CurrentCamera.CFrame.LookVector*500
 face(target-player.Character.HumanoidRootPart.Position)
 request:FireServer("Draw")
 task.wait(.22)
 if not equipped or not humanoid or humanoid.Health<=0 then return end
 local origin=tool.BowHandle.Position
 local direction=target-origin
 if direction.Magnitude>.001 then request:FireServer("Shoot",direction.Unit,origin)end
end)
tool.Unequipped:Connect(cleanup)
tool.Destroying:Connect(cleanup)
