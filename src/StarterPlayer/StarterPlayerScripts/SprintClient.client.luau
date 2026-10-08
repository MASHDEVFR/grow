local CAS=game:GetService("ContextActionService")
local UIS=game:GetService("UserInputService")
local Players=game:GetService("Players")
local TweenService=game:GetService("TweenService")
local player=Players.LocalPlayer
local remote=game.ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Sprint")
local held=false
local doubleTap=false
local lastTap=-math.huge
local function send()remote:FireServer(held or doubleTap)end
CAS:BindAction("Sprint",function(_,state)
 if state==Enum.UserInputState.Begin then held=true
 elseif state==Enum.UserInputState.End or state==Enum.UserInputState.Cancel then held=false end
 send();return Enum.ContextActionResult.Pass
end,true,Enum.KeyCode.LeftShift,Enum.KeyCode.ButtonL3)
CAS:SetTitle("Sprint","Sprint")
UIS.InputBegan:Connect(function(input,processed)
 if processed or input.KeyCode~=Enum.KeyCode.W then return end
 local now=os.clock();if now-lastTap<=.2 then doubleTap=true;send()end
 lastTap=now
end)
UIS.InputEnded:Connect(function(input)
 if input.KeyCode==Enum.KeyCode.W then doubleTap=false;send()end
end)
UIS.WindowFocusReleased:Connect(function()held=false;doubleTap=false;send()end)
player.CharacterAdded:Connect(function()held=false;doubleTap=false;send()end)
local gui=Instance.new("BillboardGui");gui.Name="Endurance";gui.Size=UDim2.fromOffset(16,100)
gui.StudsOffset=Vector3.new(3,0,0);gui.AlwaysOnTop=true;gui.ResetOnSpawn=false
gui.Parent=player:WaitForChild("PlayerGui")
local frame=Instance.new("Frame");frame.Size=UDim2.fromScale(1,1)
frame.BackgroundColor3=Color3.fromRGB(25,27,31);frame.BackgroundTransparency=.25;frame.BorderSizePixel=0;frame.Parent=gui
local fill=Instance.new("Frame");fill.Name="Bar";fill.AnchorPoint=Vector2.new(0,1)
fill.Position=UDim2.fromScale(0,1);fill.Size=UDim2.fromScale(1,1);fill.BorderSizePixel=0;fill.Parent=frame
local gradient=Instance.new("UIGradient");gradient.Rotation=90
gradient.Color=ColorSequence.new(Color3.fromRGB(220,255,210),Color3.fromRGB(64,172,64));gradient.Parent=fill
local tween
local function refresh()
 local value=math.clamp(player:GetAttribute("Endurance") or 100,0,100)
 if tween then tween:Cancel()end
 tween=TweenService:Create(fill,TweenInfo.new(.12),{Size=UDim2.fromScale(1,value/100)});tween:Play()
 fill.BackgroundColor3=value<30 and Color3.fromRGB(255,72,60) or value<55 and Color3.fromRGB(255,222,80) or Color3.new(1,1,1)
 gui.Enabled=value<100 or player:GetAttribute("SprintActif")==true
end
local function attach(character)gui.Adornee=character:WaitForChild("HumanoidRootPart")end
player.CharacterAdded:Connect(attach);if player.Character then task.spawn(attach,player.Character)end
player:GetAttributeChangedSignal("Endurance"):Connect(refresh)
player:GetAttributeChangedSignal("SprintActif"):Connect(refresh);refresh()

