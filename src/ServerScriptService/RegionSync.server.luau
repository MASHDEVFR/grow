local definitions=game.ReplicatedStorage:WaitForChild("Regions")
for _,volume in workspace:WaitForChild("Regions"):GetChildren()do
 local definition=definitions:FindFirstChild(volume.Name)
 if definition and volume:IsA("BasePart")then
  local function update()
   definition:SetAttribute("Center",volume.CFrame)
   definition:SetAttribute("Size",volume.Size)
   definition:SetAttribute("Title",volume:GetAttribute("Title") or volume.Name)
   definition:SetAttribute("Color",volume:GetAttribute("Color") or volume.Color)
  end
  update()
  volume:GetPropertyChangedSignal("CFrame"):Connect(update)
  volume:GetPropertyChangedSignal("Size"):Connect(update)
  volume:GetAttributeChangedSignal("Title"):Connect(update)
  volume:GetAttributeChangedSignal("Color"):Connect(update)
 end
end

