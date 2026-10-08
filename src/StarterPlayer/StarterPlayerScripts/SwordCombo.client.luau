local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local Poses=require(game.ReplicatedStorage:WaitForChild("SwordComboPoses"))
local rigs={}
local function rigOf(character)
 if rigs[character]then return rigs[character]end
 local joints={}
 for _,d in character:GetDescendants()do
  if (d:IsA("Motor6D") or d:IsA("AnimationConstraint")) and Poses.Idle[d.Name]then joints[d.Name]=d end
 end
 if not joints.RightShoulder then return nil end
 local rig={joints=joints,weight=0};rigs[character]=rig;return rig
end
RunService.PreSimulation:Connect(function(dt)
 for _,player in Players:GetPlayers()do
  local character=player.Character
  local humanoid=character and character:FindFirstChildOfClass("Humanoid")
  if character and humanoid and humanoid.Health>0 then
   local tool=character:FindFirstChild("EpeeTest")
   local rig=rigOf(character)
   if rig then
    if rig.tool and rig.tool~=tool then
     local oldTrail=rig.tool.Handle:FindFirstChild("CombatTrail")
     if oldTrail then oldTrail.Enabled=false end
    end
    rig.tool=tool
    local target=tool and tool:GetAttribute("VideoCombo") and 1 or 0
    rig.weight+= (target-rig.weight)*math.min(1,dt*18)
    if rig.weight>.001 then
     local start=tool and tool:GetAttribute("ComboStart")
     local index=tool and tool:GetAttribute("ComboIndex") or 1
     local elapsed=start and workspace:GetServerTimeNow()-start or math.huge
     local attacking=elapsed>=0 and elapsed<Poses.Durations[index]
     local pose=attacking and Poses.Sample(index,elapsed) or Poses.IdleAt(workspace:GetServerTimeNow())
     for name,joint in rig.joints do
      if joint.Parent then
       local weight=(name=="Root" or name=="Waist") and (attacking and rig.weight or rig.weight*.25) or rig.weight
       joint.Transform=joint.Transform:Lerp(pose[name],weight)
      end
     end
     if tool then
      local trail=tool.Handle:FindFirstChild("CombatTrail")
      if trail then trail.Enabled=attacking and elapsed>Poses.HitTimes[index]-.13 and elapsed<Poses.HitTimes[index]+.17 end
     end
    end
   end
  end
 end
 for character in rigs do if not character.Parent then rigs[character]=nil end end
end)

