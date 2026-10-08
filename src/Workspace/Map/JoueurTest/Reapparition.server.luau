local model=script.Parent
local humanoid=model:WaitForChild("Humanoid")
local spawn=model:GetPivot()
local template=model:Clone()
template.Parent=nil
humanoid.HealthDisplayType=Enum.HumanoidHealthDisplayType.AlwaysOn
humanoid.DisplayDistanceType=Enum.HumanoidDisplayDistanceType.Viewer
humanoid.HealthDisplayDistance=70
humanoid.NameDisplayDistance=70
humanoid.Died:Connect(function()
 task.wait(3)
 if not model.Parent then template:Destroy();return end
 local replacement=template:Clone()
 replacement.Humanoid.Health=replacement.Humanoid.MaxHealth
 replacement:PivotTo(spawn)
 replacement.Parent=model.Parent
 model:Destroy();template:Destroy()
end)

