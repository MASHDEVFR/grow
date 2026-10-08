-- StarterCharacter fixes the rig to R15; each player keeps their own avatar appearance.
local Players=game:GetService("Players")
local function watch(player)
 player.CharacterAdded:Connect(function(character)
  local humanoid=character:WaitForChild("Humanoid")
  assert(humanoid.RigType==Enum.HumanoidRigType.R15,"Grow requires R15")
  local ok,description=pcall(function()return Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)end)
  if ok and player.Character==character then
   local applied,err=pcall(function()humanoid:ApplyDescriptionAsync(description)end)
   description:Destroy()
   if not applied then warn("Apparence R15 : "..tostring(err))end
  elseif not ok then warn("Apparence indisponible; personnage R15 standard conservé")end
 end)
end
Players.PlayerAdded:Connect(watch)
for _,p in Players:GetPlayers()do watch(p)end
