-- Fresh sessions: original client geometry has no point until SetPoint runs.
local A=MortoizesAuctions;local E=ElvUI[1]
local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
local function near(a,b) return type(a)=='number' and math.abs(a-b)<.01 end
local function sameRect(a,b)
 local x,y,w,h=A:UIRect(a);local bx,by,bw,bh=A:UIRect(b)
 return near(x,bx) and near(y,by) and near(w,bw) and near(h,bh)
end
INIT();drain()
if COLD_SCENARIO=='geometry' then
 UIParent:SetScale(.8)
 for i,scale in ipairs({.65,1,1.35}) do
  local f=CreateFrame('Frame',nil,UIParent);f:SetSize(718,640);f:SetScale(scale)
  check(f:GetNumPoints()==0 and f:GetPoint()==nil and f:GetLeft()==nil and f:GetTop()==nil,'unplaced geometry stays undefined in the client primitive')
  local x,y,w,h=A:UIRect(f)
  check(near(w,718*scale) and near(h,640*scale) and near(x,(UIParent:GetWidth()-w)/2) and near(y,(UIParent:GetHeight()-h)/2),'unplaced rectangle uses centered scaled dimensions')
  check(f:GetNumPoints()==0,'rectangle query does not invent a frame anchor')
  local r=A:EnsurePosition('coldGeometry'..i,f,w,h);A:BindPosition(r.key)
  check(r.anchor.mover and sameRect(f,r.anchor),'first mover placement uses concrete coordinates at each scale')
 end
 local relative=CreateFrame('Frame',nil,UIParent);relative:SetSize(400,300);relative:SetScale(1.2)
 relative:SetPoint('TOPLEFT',UIParent,'TOPLEFT',200,-100)
 for _,point in ipairs({'TOPLEFT','TOP','TOPRIGHT','LEFT','CENTER','RIGHT','BOTTOMLEFT','BOTTOM','BOTTOMRIGHT'}) do
  local f=CreateFrame('Frame',nil,relative);f:SetSize(180,120);f:SetScale(.7)
  f:SetPoint(point,relative,point,17,-23)
  local x,y,w,h=A:UIRect(f)
  f.GetLeft=function() return nil end;f.GetTop=function() return nil end
  local px,py,pw,ph=A:UIRect(f)
  check(near(x,px) and near(y,py) and near(w,pw) and near(h,ph),'pending layout preserves existing '..point..' anchor and relative scales')
 end
 return checks
end

local scenario=COLD_SCENARIO
local key=scenario:find('guide',1,true) and 'guide' or scenario:find('disenchant',1,true) and 'disenchant' or 'recipes'
local atAuction=scenario:find('auction',1,true)~=nil
if atAuction then AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain() end
if scenario=='recipes_profession' then A.liveWorkshop='Cooking';A:CaptureKnownRecipes() end
if scenario=='recipes_detached_auction' then A.db.settings.companionDetached={recipes=true} end
if scenario=='recipes_auto_off_auction' then A.db.settings.companionAuto=false end
if scenario=='recipes_profile_auction' then E.db.movers.MortoizesAuctions_recipesMover='TOPLEFT,UIParent,TOPLEFT,260,-170' end
local observedUnplaced=false
local original=A.RegisterTool
function A:RegisterTool(k,f)
 if not f.workspaceReady then observedUnplaced=f:GetPoint()==nil and f:GetLeft()==nil and f:GetTop()==nil end
 return original(self,k,f)
end
if scenario=='recipes_combat_auction' then
 COMBAT=true;A.window.skilletButton.scripts.OnClick(A.window.skilletButton)
 check(not A.recipePicker and A.pendingWorkspace,'combat defers first recipe creation')
 COMBAT=false;A:WorkspaceTick()
elseif key=='recipes' and atAuction then
 A.window.skilletButton.scripts.OnClick(A.window.skilletButton)
elseif scenario=='recipes_profession' then A:ShowRecipePicker('185',true)
else
 local button=key=='guide' and 'RightButton' or key=='disenchant' and 'MiddleButton' or 'LeftButton'
 if atAuction then A:ToggleTool(key,'auction') else A.launcher.scripts.OnClick(A.launcher,button) end
end
drain()
local f=A:ToolFrame(key);local r=A.uiPositions[key]
check(f and f:IsShown() and f.workspaceReady,'cold tool opens and finishes registration: '..scenario)
check(r and r.anchor.mover and f.attachButton,'native mover and attachment controls are created: '..scenario)
if key=='recipes' and atAuction then check(observedUnplaced,'reported AH route reaches registration with an unplaced browser') end
local x,y,w,h=A:UIRect(f)
check(type(x)=='number' and type(y)=='number' and w>0 and h>0,'cold tool receives a usable rectangle')
if atAuction and scenario~='recipes_detached_auction' and scenario~='recipes_auto_off_auction' then
 check(A.workspaceAttached==key and E.DisabledMovers[r.name],'attached companion keeps its own mover disabled')
 A:DetachTool(key)
end
check(not A.workspaceAttached and sameRect(f,r.anchor),'detached browser follows its concrete independent anchor')
if scenario=='recipes_profile_auction' then
 local px,py=A:UIRect(r.anchor)
 check(near(px,260) and near(py,170),'cold registration retains native saved profile coordinates')
elseif key=='recipes' and atAuction then
 local px,py,pw,ph=A:UIRect(r.anchor)
 check(near(px,(UIParent:GetWidth()-pw)/2) and near(py,(UIParent:GetHeight()-ph)/2),'first independent position defaults to screen center')
end
local mover=r.anchor.mover
local selection=key=='recipes' and f.selectedIndex
A:HideToolPresentation(f);A:OpenTool(key,'launcher');drain()
check(A.uiPositions[key].anchor.mover==mover and f:IsShown(),'reopening reuses the registered native mover')
if key=='recipes' then check(f.selectedIndex==selection,'recipe selection survives reopening') end
if atAuction then
 A:SetToolAttached(key,true)
 check(A.workspaceAttached==key and f:IsShown(),'reattaching works after a cold open')
end
return checks
