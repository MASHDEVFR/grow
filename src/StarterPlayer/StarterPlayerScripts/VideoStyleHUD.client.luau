-- HUD inspired by the supplied video; reads existing player data only.
local Players=game:GetService("Players")
local UIS=game:GetService("UserInputService")
local player=Players.LocalPlayer
local gui=Instance.new("ScreenGui")
gui.Name="VideoStyleHUD";gui.ResetOnSpawn=false;gui.DisplayOrder=20
gui.Parent=player:WaitForChild("PlayerGui")
local C=Color3.fromRGB
local function stroke(p,thickness,context)
 local s=Instance.new("UIStroke");s.Color=C(16,19,25);s.Thickness=thickness
 s.ApplyStrokeMode=context and Enum.ApplyStrokeMode.Contextual or Enum.ApplyStrokeMode.Border;s.Parent=p
end
local function label(parent,name,text,color,size,pos)
 local l=Instance.new("TextLabel");l.Name=name;l.BackgroundTransparency=1
 l.Text=text;l.Font=Enum.Font.FredokaOne;l.TextColor3=color;l.TextScaled=true
 l.Size=size;l.Position=pos;l.Parent=parent;stroke(l,2,true)
 local limit=Instance.new("UITextSizeConstraint");limit.MinTextSize=12;limit.MaxTextSize=38;limit.Parent=l
 return l
end
local function box(parent,name,size,pos,color,anchor)
 local f=Instance.new("Frame");f.Name=name;f.Size=size;f.Position=pos
 f.AnchorPoint=anchor or Vector2.zero;f.BackgroundColor3=color;f.BorderSizePixel=0;f.Parent=parent
 return f
end
local function button(parent,name,text,color,size,pos)
 local b=Instance.new("TextButton");b.Name=name;b.Size=size;b.Position=pos;b.Text=""
 b.BackgroundColor3=color;b.BorderSizePixel=0;b.Parent=parent;stroke(b,3)
 local corner=Instance.new("UICorner");corner.CornerRadius=UDim.new(0,3);corner.Parent=b
 local grad=Instance.new("UIGradient");grad.Rotation=90;grad.Color=ColorSequence.new(color:Lerp(C(255,255,255),.15),color);grad.Parent=b
 label(b,"Caption",text,C(255,255,255),UDim2.fromScale(.93,.8),UDim2.fromScale(.035,.1))
 return b
end
local left=box(gui,"LeftButtons",UDim2.fromOffset(150,122),UDim2.new(0,16,.45,0),C(0,0,0))
left.BackgroundTransparency=1
local right=box(gui,"RightButtons",UDim2.fromOffset(60,154),UDim2.new(1,-16,.45,0),C(0,0,0),Vector2.new(1,0));right.BackgroundTransparency=1
local counters=box(gui,"Counters",UDim2.fromOffset(290,90),UDim2.new(0,16,1,-16),C(0,0,0),Vector2.new(0,1));counters.BackgroundTransparency=1
local shop=button(left,"ShopButton","Boutique",C(83,223,20),UDim2.fromOffset(150,54),UDim2.fromOffset(0,0))
local index=button(left,"IndexButton","Indice",C(17,205,234),UDim2.fromOffset(150,54),UDim2.fromOffset(0,68))
local egg=button(right,"EggCategoryButton","",C(247,53,64),UDim2.fromOffset(60,64),UDim2.fromOffset(0,0))
local paw=button(right,"PawCategoryButton","",C(255,172,65),UDim2.fromOffset(60,64),UDim2.fromOffset(0,90))
-- Icons supplied in Spin a Card / Essential UI Pack.
local function icon(parent,name,asset,size,pos)
 local img=Instance.new("ImageLabel");img.Name=name;img.BackgroundTransparency=1
 img.Image=asset;img.Size=size;img.Position=pos;img.ScaleType=Enum.ScaleType.Fit
 img.ZIndex=3;img.Parent=parent;return img
end
for _,buttonObject in {shop,index} do
 buttonObject.Caption.Size=UDim2.fromScale(.71,.8)
 buttonObject.Caption.Position=UDim2.fromScale(.27,.1)
end
icon(shop,"ShopIcon","rbxassetid://97493315422791",UDim2.fromScale(.24,.8),UDim2.fromScale(.015,.1))
icon(index,"IndexIcon","rbxassetid://138787751104353",UDim2.fromScale(.24,.8),UDim2.fromScale(.015,.1))
local function oval(parent,pos,size,color)
 local f=box(parent,"Icon",size,pos,color)
 local round=Instance.new("UICorner");round.CornerRadius=UDim.new(1,0);round.Parent=f
 stroke(f,2);return f
end
oval(egg,UDim2.fromScale(.26,.16),UDim2.fromScale(.48,.68),C(255,228,159))
oval(paw,UDim2.fromScale(.3,.47),UDim2.fromScale(.43,.34),C(250,184,85))
for _,v in {Vector2.new(.18,.28),Vector2.new(.4,.17),Vector2.new(.63,.26)} do oval(paw,UDim2.fromScale(v.X,v.Y),UDim2.fromScale(.18,.24),C(255,224,175)) end
local level=label(counters,"Level","◆ Niv. 1",C(51,189,255),UDim2.fromOffset(280,38),UDim2.fromOffset(0,0));level.TextXAlignment=Enum.TextXAlignment.Left
local money=label(counters,"Money","$ —",C(67,249,58),UDim2.fromOffset(280,44),UDim2.fromOffset(0,43));money.TextXAlignment=Enum.TextXAlignment.Left
icon(counters,"CashIcon","rbxassetid://93178507289113",UDim2.fromOffset(36,36),UDim2.fromOffset(0,47))
money.Position=UDim2.fromOffset(43,43);money.Size=UDim2.fromOffset(247,44)
local zone=label(gui,"ZoneName","",C(255,255,255),UDim2.new(.5,0,0,30),UDim2.new(.25,0,0,16))
local overlay=box(gui,"PanelOverlay",UDim2.fromScale(1,1),UDim2.fromScale(0,0),C(0,0,0));overlay.BackgroundTransparency=.4;overlay.Visible=false
local panel=box(overlay,"Panel",UDim2.fromScale(.64,.68),UDim2.fromScale(.5,.5),C(43,116,184),Vector2.new(.5,.5))
stroke(panel,4)
local pattern=icon(panel,"PackPattern","rbxassetid://121480522",UDim2.fromScale(1,1),UDim2.fromScale(0,0))
pattern.ScaleType=Enum.ScaleType.Tile;pattern.TileSize=UDim2.fromOffset(64,64)
pattern.ImageTransparency=.94;pattern.ZIndex=1
local panelRound=Instance.new("UICorner");panelRound.CornerRadius=UDim.new(0,12);panelRound.Parent=panel
local title=label(panel,"Title","INDICE",C(255,255,255),UDim2.new(1,-110,0,58),UDim2.fromOffset(18,6))
title.TextXAlignment=Enum.TextXAlignment.Left
local close=button(panel,"CloseButton","X",C(247,65,76),UDim2.fromOffset(46,46),UDim2.new(1,-60,0,12))
title.ZIndex=4;close.ZIndex=4
local shadow=box(overlay,"PanelShadow",panel.Size,UDim2.new(.5,8,.5,8),C(12,19,32),Vector2.new(.5,.5))
shadow.BackgroundTransparency=.55;shadow.ZIndex=1;panel.ZIndex=2
local shadowRound=Instance.new("UICorner");shadowRound.CornerRadius=UDim.new(0,12);shadowRound.Parent=shadow
local body=box(panel,"Body",UDim2.new(1,-32,1,-94),UDim2.fromOffset(16,78),C(226,241,255))
body.ZIndex=3
local content=label(body,"Content","",C(32,48,69),UDim2.new(1,-36,1,-24),UDim2.fromOffset(18,12))
content.ZIndex=4;content.TextWrapped=true;content.TextYAlignment=Enum.TextYAlignment.Top
content:FindFirstChildOfClass("UIStroke").Enabled=false
content:FindFirstChildOfClass("UITextSizeConstraint").MaxTextSize=26
local function compact(n)
 if n>=1000000 then return string.format("%.1fM",n/1000000) end
 if n>=1000 then return string.format("%.1fK",n/1000) end
 return tostring(math.floor(n))
end
assert(compact(1500)=="1.5K" and compact(12)=="12")
local selected
local function update()
 level.Text="◆ Niv. "..tostring(player:GetAttribute("Level") or 1)
 local stats=player:FindFirstChild("leaderstats")
 local coins=stats and (stats:FindFirstChild("Coins") or stats:FindFirstChild("Cash") or stats:FindFirstChild("Money"))
 local value=coins and coins.Value or player:GetAttribute("Coins") or player:GetAttribute("Cash") or player:GetAttribute("Money")
 money.Text=type(value)=="number" and "$ "..compact(value) or "$ —"
 if selected=="Dragons" then
  content.Text=(player:GetAttribute("MonsterName") or "Aucun dragon pour le moment").."\n\nRareté : "..(player:GetAttribute("Rarity") or "—").."\nNiveau : "..tostring(player:GetAttribute("Level") or 1).."\nMutation : "..tostring(player:GetAttribute("Mutation") or 0).."%"
 end
end
local function open(key)
 selected=key;overlay.Visible=true
 if key=="Shop" then title.Text="BOUTIQUE";panel.BackgroundColor3=C(83,200,31);content.Text="La boutique arrive bientôt.\n\nAucun achat n'est disponible pour le moment."
 elseif key=="Index" then title.Text="INDICE";panel.BackgroundColor3=C(15,185,222);content.Text="Rejoins ton camp et explore les cinq biomes.\n\nLes clairières accueillent les dragons et mini-boss.\n\nMaj : sprinter • Alt : verrouiller la caméra\n\nLa rivière se traverse en marchant. Les entrées et les berges sont aménagées."
 elseif key=="Eggs" then title.Text="ŒUFS";panel.BackgroundColor3=C(243,73,81);content.Text="Les œufs de dragons arrivent bientôt.\n\nLes œufs disponibles apparaîtront ici."
 else title.Text="MES DRAGONS";panel.BackgroundColor3=C(245,166,55);update() end
 gui:SetAttribute("OpenedPanel",key)
end
for b,key in {[shop]="Shop",[index]="Index",[egg]="Eggs",[paw]="Dragons"} do
 local callback=function() open(key) end
 b.Activated:Connect(callback)
end
local function hide() overlay.Visible=false;selected=nil;gui:SetAttribute("OpenedPanel","") end
close.Activated:Connect(hide)
UIS.InputBegan:Connect(function(input,processed) if not processed and input.KeyCode==Enum.KeyCode.Escape then hide() end end)
local function resize()
 local scale=math.clamp(workspace.CurrentCamera.ViewportSize.X/1600,.7,1.1)
 for _,holder in {left,right,counters} do
  local s=holder:FindFirstChildOfClass("UIScale") or Instance.new("UIScale");s.Scale=scale;s.Parent=holder
 end
end
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize);resize()
player.AttributeChanged:Connect(update);update()
-- ponytail: polling also catches leaderstats values created after join; event binding if more counters are added.
task.spawn(function()
 while gui.Parent do
  update()
  local c=player.Character local r=c and c:FindFirstChild("HumanoidRootPart")
  if r and math.abs(r.Position.Z)<400 then
   local x=r.Position.X
   zone.Text=x< -650 and "DÉSERT" or x< -350 and "GLACIER" or x>650 and "ASTRAL" or x>350 and "SAKURA" or "JUNGLE"
  else zone.Text="" end
  task.wait(1)
 end
end)
