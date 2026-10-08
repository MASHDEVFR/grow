-- Client-only atmosphere: fades out at combat boundaries; camps keep original lighting.
local Players=game:GetService("Players")
local Lighting=game:GetService("Lighting")
local player=Players.LocalPlayer
local V=Vector3.new
local C=Color3.fromRGB
local FADE_DISTANCE=60
local MAX_RAIN=75
local atmosphere=Lighting:FindFirstChildOfClass("Atmosphere")
local bloom=Lighting:FindFirstChildOfClass("BloomEffect")
local rays=Lighting:FindFirstChildOfClass("SunRaysEffect")
local original={Brightness=Lighting.Brightness,ClockTime=Lighting.ClockTime,Ambient=Lighting.Ambient,OutdoorAmbient=Lighting.OutdoorAmbient}
local originalAtmos=atmosphere and {Density=atmosphere.Density,Haze=atmosphere.Haze,Color=atmosphere.Color,Decay=atmosphere.Decay,Glare=atmosphere.Glare}
local originalBloom=bloom and bloom.Intensity
local originalRays=rays and rays.Intensity
local tint=Instance.new("ColorCorrectionEffect");tint.Name="DragonWeatherTint";tint.Parent=Lighting
local clouds=Instance.new("Clouds");clouds.Name="DragonWeatherClouds";clouds.Cover=0;clouds.Density=.55;clouds.Color=C(126,137,149);clouds.Parent=workspace.Terrain
local fx=Instance.new("Folder");fx.Name="DragonWeatherLocal";fx.Parent=workspace
local function host(name,size)
 local p=Instance.new("Part");p.Name=name;p.Anchored=true;p.Size=size;p.Transparency=1;p.CanCollide=false;p.CanTouch=false;p.CanQuery=false;p.Parent=fx;return p
end
local rainPart=host("Bruine",V(65,.2,65))
local rain=Instance.new("ParticleEmitter")
rain.Name="PluieFine";rain.Texture="rbxasset://textures/particles/sparkles_main.dds"
rain.EmissionDirection=Enum.NormalId.Bottom;rain.Orientation=Enum.ParticleOrientation.VelocityParallel
rain.Color=ColorSequence.new(C(155,176,193));rain.LightEmission=0;rain.LightInfluence=.7
rain.Size=NumberSequence.new(.12);rain.Squash=NumberSequence.new(-.85)
rain.Transparency=NumberSequence.new(.64);rain.Lifetime=NumberRange.new(.55,.8);rain.Speed=NumberRange.new(50,60)
rain.Acceleration=V(-4,-8,1);rain.SpreadAngle=Vector2.new(4,4);rain.Rate=0;rain.Parent=rainPart
local mistPart=host("BrumeBasse",V(80,1,80))
local mist=Instance.new("ParticleEmitter")
mist.Name="Brume";mist.Texture="rbxasset://textures/particles/smoke_main.dds";mist.Rate=0
mist.Lifetime=NumberRange.new(5,8);mist.Speed=NumberRange.new(.7,1.4);mist.EmissionDirection=Enum.NormalId.Right
mist.Size=NumberSequence.new({NumberSequenceKeypoint.new(0,12),NumberSequenceKeypoint.new(1,24)})
mist.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,1),NumberSequenceKeypoint.new(.25,.955),NumberSequenceKeypoint.new(.7,.955),NumberSequenceKeypoint.new(1,1)})
mist.Color=ColorSequence.new(C(141,166,164));mist.LightEmission=0;mist.LightInfluence=.8;mist.RotSpeed=NumberRange.new(-8,8);mist.Parent=mistPart
local blend=0
local function zoneWeight(pos)
 return math.clamp(math.min(400-math.abs(pos.Z),1000-math.abs(pos.X))/FADE_DISTANCE,0,1)
end
assert(zoneWeight(V(0,0,0))==1 and zoneWeight(V(0,0,430))==0 and zoneWeight(V(1030,0,0))==0 and zoneWeight(V(0,0,370))==.5)
local ray=RaycastParams.new();ray.FilterType=Enum.RaycastFilterType.Exclude
while script.Parent do
 local character=player.Character
 local root=character and character:FindFirstChild("HumanoidRootPart")
 local target=root and zoneWeight(root.Position) or 0
 blend+=(target-blend)*.18
 if target==0 and blend<.001 then blend=0 end
 local storm=.5+.5*math.sin(workspace:GetServerTimeNow()*math.pi*2/180)
 Lighting.Brightness=original.Brightness+((1.25-storm*.2)-original.Brightness)*blend
 Lighting.ClockTime=original.ClockTime+(16.7-original.ClockTime)*blend
 Lighting.Ambient=original.Ambient:Lerp(C(64,73,79),blend)
 Lighting.OutdoorAmbient=original.OutdoorAmbient:Lerp(C(83,96,99),blend)
 if atmosphere then
  atmosphere.Density=originalAtmos.Density+(.235-originalAtmos.Density)*blend
  atmosphere.Haze=originalAtmos.Haze+(1.15-originalAtmos.Haze)*blend
  atmosphere.Color=originalAtmos.Color:Lerp(C(139,164,169),blend)
  atmosphere.Decay=originalAtmos.Decay:Lerp(C(82,100,120),blend)
  atmosphere.Glare=originalAtmos.Glare*(1-blend)
 end
 if bloom then bloom.Intensity=originalBloom+(.07-originalBloom)*blend end
 if rays then rays.Intensity=originalRays*(1-blend*.9) end
 tint.Brightness=-.035*blend;tint.Contrast=.035*blend;tint.Saturation=-.09*blend;tint.TintColor=C(255,255,255):Lerp(C(211,225,235),blend)
 clouds.Cover=(.68+.12*storm)*blend
 if root and blend>.01 then
  local p=root.Position
  rainPart.Position=V(math.clamp(p.X,-965,965),p.Y+36,math.clamp(p.Z,-365,365))
  mistPart.Position=V(math.clamp(p.X,-955,955),2.8,math.clamp(p.Z,-355,355))
  ray.FilterDescendantsInstances={character,fx}
  local sheltered=workspace:Raycast(p,V(0,75,0),ray)~=nil
  rain.Rate=sheltered and 0 or MAX_RAIN*storm*blend
  mist.Rate=1.3*blend
 else rain.Rate=0;mist.Rate=0 end
 script:SetAttribute("ZoneBlend",blend)
 task.wait(.2)
end
for key,value in original do Lighting[key]=value end
if atmosphere then for key,value in originalAtmos do atmosphere[key]=value end end
if bloom then bloom.Intensity=originalBloom end
if rays then rays.Intensity=originalRays end
fx:Destroy();clouds:Destroy();tint:Destroy()
