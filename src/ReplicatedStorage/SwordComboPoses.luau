-- Sword pack curves retargeted to R15; the third video combo remains available.
local Packs=require(script.Parent:WaitForChild("SwordPackClips"))
local function r(x,y,z)return CFrame.Angles(math.rad(-x),math.rad(y),math.rad(z))end
local function pose(shoulder,elbow,wrist,waist,left,root)
 return {RightShoulder=r(table.unpack(shoulder)),RightElbow=r(elbow,0,0),RightWrist=r(table.unpack(wrist)),Waist=r(0,waist,0),LeftShoulder=r(table.unpack(left)),Root=CFrame.new(0,root or 0,0)}
end
local idle=pose({-18,5,12},-12,{-20,0,-18},-12,{-8,0,-8})
local legacyIdle=idle
local function guard(time)
 local source=Packs.Sample(1,time%Packs.Clips[1].duration)
 local out={}
 for name,cf in legacyIdle do out[name]=cf end
 for name,cf in source do
  local weight=(name=="RightShoulder" or name=="LeftShoulder") and .4 or name=="RightElbow" and .5 or .2
  out[name]=(out[name] or CFrame.identity):Lerp(cf,weight)
 end
 return out
end
idle=guard(0)
local third={
 {0,idle},
 {.12,pose({-20,-35,75},-45,{-45,0,25},-48,{-48,0,-38},-.20)},
 {.25,pose({-95,0,75},-12,{-10,0,35},-10,{-25,0,-55},-.08)},
 {.39,pose({-145,55,-25},-35,{10,0,-20},68,{-42,0,-18},.10)},
 {.52,pose({-65,25,-65},-22,{-20,0,-35},30,{-25,0,-38})},
 {.82,idle},
}
local M={Idle=idle,HitTimes={.30,.50,.31},Durations={.74,.82,.82}}
function M.IdleAt(time)return guard(time)end
function M.Sample(index,time)
 if index<=2 then
  local duration=M.Durations[index]
  local clipIndex=index==1 and 3 or 2
  local progress=math.clamp(time/duration,0,1)
  local source=Packs.Sample(clipIndex,progress*Packs.Clips[clipIndex].duration)
  local weight=math.min(time/.10,(duration-time)/.14,1)
  weight=math.clamp(weight,0,1);weight=weight*weight*(3-2*weight)
  local out={}
  for name,cf in idle do out[name]=cf:Lerp(source[name] or cf,weight)end
  return out
 end
 assert(index==3,"Invalid combo")
 local frames=third
 if time<=0 then return idle end
 for i=2,#frames do
  if time<=frames[i][1]then
   local prev,next=frames[i-1],frames[i]
   local alpha=math.clamp((time-prev[1])/(next[1]-prev[1]),0,1)
   alpha=alpha*alpha*(3-2*alpha)
   local out={};for name,cf in idle do out[name]=(prev[2][name] or cf):Lerp(next[2][name] or cf,alpha)end;return out
  end
 end
 return idle
end
for i,duration in M.Durations do assert(M.HitTimes[i]<duration)end
for k=2,#third do assert(third[k][1]>third[k-1][1])end
return M

