local Tool=script.Parent
local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local Request=Tool:WaitForChild("CombatRequest")
local function blockOff()Request:FireServer("Block",false)end
local function action(name,state)
 if state~=Enum.UserInputState.Begin then
  if name=="GrowBlock"then blockOff()end
  return Enum.ContextActionResult.Sink
 end
 local c=Players.LocalPlayer.Character
 local root=c and c:FindFirstChild("HumanoidRootPart")
 if not root then return Enum.ContextActionResult.Pass end
 if name=="GrowBlock"then Request:FireServer("Block",true)
 elseif name=="GrowDash"then
  local dir=c.Humanoid.MoveDirection
  if dir.Magnitude<.1 then dir=-root.CFrame.LookVector end
  Request:FireServer("Dash",dir)
 else Request:FireServer(name=="GrowHeavy"and"Heavy"or"Counter")end
 return Enum.ContextActionResult.Sink
end
local bindings={
 {"GrowBlock","Garde",Enum.UserInputType.MouseButton2,Enum.KeyCode.ButtonL2},
 {"GrowHeavy","Lourd",Enum.KeyCode.T,Enum.KeyCode.ButtonY},
 {"GrowCounter","Contre",Enum.KeyCode.F,Enum.KeyCode.ButtonB},
 {"GrowDash","Esquive",Enum.KeyCode.Q,Enum.KeyCode.ButtonR1},
}
Tool.Equipped:Connect(function()
 for i,b in bindings do
  CAS:BindAction(b[1],action,true,b[3],b[4]);CAS:SetTitle(b[1],b[2])
  CAS:SetPosition(b[1],UDim2.new(1,-80-(i-1)%2*85,1,-190-math.floor((i-1)/2)*70))
 end
end)
local function cleanup()
 blockOff();for _,b in bindings do CAS:UnbindAction(b[1])end
end
Tool.Unequipped:Connect(cleanup)
UIS.WindowFocusReleased:Connect(blockOff)
Tool.Destroying:Connect(cleanup)
