local character=script.Parent
local animate=character:WaitForChild("Animate")
local humanoid=character:WaitForChild("Humanoid")
local defaults={idle=507766388,walk=507777826,run=507767714,jump=507765000,
 fall=507767968,climb=507765644,swim=507784897,swimidle=507785072}
-- The avatar's private idle clip failed to load; use the public R15 locomotion set.
animate.Enabled=false
for name,id in defaults do
 local group=animate:FindFirstChild(name)
 if group then
  for _,animation in group:GetChildren()do
   if animation:IsA("Animation")then animation.AnimationId="rbxassetid://"..id end
  end
 end
end
local animator=humanoid:WaitForChild("Animator")
for _,track in animator:GetPlayingAnimationTracks()do track:Stop(0)end
animate.Enabled=true
