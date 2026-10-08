-- StarterCharacter fixes the rig to R15; each player keeps their own avatar appearance.
local Players=game:GetService("Players")
-- Animations de l'avatar laissées de côté : celles par défaut (AnimationDefaults) restent en place,
-- sinon l'apparence appliquée après coup ramènerait un idle privé qui ne se charge pas.
local AVATAR_ANIMATIONS={"ClimbAnimation","FallAnimation","IdleAnimation","JumpAnimation","MoodAnimation","RunAnimation","SwimAnimation","WalkAnimation"}
local descriptions={} -- apparence lue une seule fois par joueur (appel web), réutilisée à chaque réapparition
local function descriptionOf(player)
 if not descriptions[player]then
  local description=Players:GetHumanoidDescriptionFromUserIdAsync(player.UserId)
  for _,name in AVATAR_ANIMATIONS do description[name]=0 end
  descriptions[player]=description
 end
 return descriptions[player]:Clone()
end
local function watch(player)
 player.CharacterAdded:Connect(function(character)
  local humanoid=character:WaitForChild("Humanoid")
  assert(humanoid.RigType==Enum.HumanoidRigType.R15,"Grow requires R15")
  local ok,description=pcall(descriptionOf,player)
  if not ok then warn("Apparence indisponible; personnage R15 standard conservé");return end
  if player.Character==character then
   local applied,err=pcall(function()humanoid:ApplyDescriptionAsync(description)end)
   if not applied then warn("Apparence R15 : "..tostring(err))end
  end
  description:Destroy()
 end)
end
Players.PlayerAdded:Connect(watch)
for _,p in Players:GetPlayers()do watch(p)end
Players.PlayerRemoving:Connect(function(player)
 if descriptions[player]then descriptions[player]:Destroy();descriptions[player]=nil end
end)
