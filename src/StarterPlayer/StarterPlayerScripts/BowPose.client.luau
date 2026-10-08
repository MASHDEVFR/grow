local Players=game:GetService("Players")
local RunService=game:GetService("RunService")
local rigs={}
local function rotate(x,y,z)return CFrame.Angles(math.rad(-x),math.rad(y),math.rad(z))end
RunService.PreSimulation:Connect(function(dt)
 for _,player in Players:GetPlayers()do
  local character=player.Character
  if character then
   local rig=rigs[character]
   if not rig then
    rig={weight=0,joints={}};rigs[character]=rig
    for _,joint in character:GetDescendants()do
     if joint:IsA("AnimationConstraint") or joint:IsA("Motor6D")then rig.joints[joint.Name]=joint end
    end
   end
   local tool=character:FindFirstChild("Arc")
   local target=tool and 1 or 0
   rig.weight+=(target-rig.weight)*math.min(dt*15,1)
   if rig.weight>.001 then
    local aim=tool and tool:GetAttribute("Aiming")
    local shot=tool and tool:GetAttribute("ShotAt")
    local recoil=shot and math.clamp(1-(workspace:GetServerTimeNow()-shot)/.3,0,1) or 0
    local poses={RightShoulder=rotate(aim and 82 or 48,-8,8),RightElbow=rotate(8,0,0),
     LeftShoulder=rotate(aim and 72 or 25,0,-32),LeftElbow=rotate(aim and 105-recoil*45 or 50,0,0)}
    for name,pose in poses do
     local joint=rig.joints[name];if joint then joint.Transform=joint.Transform:Lerp(pose,rig.weight)end
    end
   end
  end
 end
end)
Players.PlayerRemoving:Connect(function(player)if player.Character then rigs[player.Character]=nil end end)
Players.PlayerAdded:Connect(function(player)player.CharacterRemoving:Connect(function(c)rigs[c]=nil end)end)
for _,player in Players:GetPlayers()do player.CharacterRemoving:Connect(function(c)rigs[c]=nil end)end

