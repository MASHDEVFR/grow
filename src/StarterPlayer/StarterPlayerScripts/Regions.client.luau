local player=game:GetService("Players").LocalPlayer
local TweenService=game:GetService("TweenService")
local regions=game.ReplicatedStorage:WaitForChild("Regions")
local gui=Instance.new("ScreenGui");gui.Name="Regions";gui.ResetOnSpawn=false;gui.Parent=player:WaitForChild("PlayerGui")
local label=Instance.new("TextLabel");label.Name="RegionName";label.AnchorPoint=Vector2.new(.5,0)
label.Position=UDim2.fromScale(.5,.08);label.Size=UDim2.new(.8,0,0,56)
label.BackgroundTransparency=1;label.Font=Enum.Font.GothamBold;label.TextSize=30
label.TextStrokeTransparency=.5;label.TextTransparency=1;label.Parent=gui
local lastRegion
local serial=0
local tween
local function announce(region)
 serial+=1;local current=serial
 if tween then tween:Cancel()end
 label.Text=region:GetAttribute("Title") or region.Name
 label.TextColor3=region:GetAttribute("Color") or Color3.new(1,1,1)
 tween=TweenService:Create(label,TweenInfo.new(.5),{TextTransparency=0});tween:Play()
 task.delay(4,function()
  if serial~=current then return end
  tween=TweenService:Create(label,TweenInfo.new(1),{TextTransparency=1});tween:Play()
 end)
end
while task.wait(.2)do
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local found
 if root then
  for _,region in regions:GetChildren()do
   local p=region:GetAttribute("Center"):PointToObjectSpace(root.Position)
   local half=region:GetAttribute("Size")*.5
   if math.abs(p.X)<=half.X and math.abs(p.Y)<=half.Y and math.abs(p.Z)<=half.Z then found=region;break end
  end
 end
 if found~=lastRegion then
  lastRegion=found;player:SetAttribute("CurrentRegion",found and found.Name or nil)
  if found then announce(found)else serial+=1;if tween then tween:Cancel()end;label.TextTransparency=1 end
 end
end

