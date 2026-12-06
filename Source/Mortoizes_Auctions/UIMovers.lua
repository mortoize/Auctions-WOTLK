local A=MortoizesAuctions
local E=ElvUI[1]
local records={}
A.uiPositions=records
local function combat() return InCombatLockdown and InCombatLockdown() end
local labels={auction={'Auction house','Aukciós ház'},launcher={'Launcher','Gyorsgomb'},recipes={'Recipe browser','Receptböngésző'},guide={'Profession guide','Szakmaútmutató'},disenchant={'Disenchant','Disenchant'}}
function A:UIScale(frame)
 if frame.GetEffectiveScale and UIParent.GetEffectiveScale then return frame:GetEffectiveScale()/UIParent:GetEffectiveScale() end
 local scale=1
 while frame and frame~=UIParent do scale=scale*(frame.GetScale and frame:GetScale() or 1);frame=frame:GetParent() end
 return scale
end
-- UIParent units with a top-left origin, including differently scaled panels.
function A:UIRect(frame,depth)
 if frame==UIParent then return 0,0,UIParent:GetWidth(),UIParent:GetHeight() end
 depth=(depth or 0)+1
 local scale=self:UIScale(frame);local w,h=frame:GetWidth()*scale,frame:GetHeight()*scale
 if frame.GetLeft and frame.GetTop then
  local x,top=frame:GetLeft(),frame:GetTop()
  if x and top then return x*scale,UIParent:GetHeight()-top*scale,w,h end
 end
 if depth>12 then return 0,0,w,h end
 local point,relative,anchor,x,y=frame:GetPoint()
 -- A newly created tool can reach registration before its first layout.
 -- Seed its mover at screen center; saved profiles and attachment override it.
 if not point then return (UIParent:GetWidth()-w)/2,(UIParent:GetHeight()-h)/2,w,h end
 if type(relative)=='number' then x,y=relative,anchor;relative=frame:GetParent();anchor=point end
 if type(relative)=='string' then relative=_G[relative] end
 relative=relative or UIParent;anchor=anchor or point
 local rx,ry,rw,rh=self:UIRect(relative,depth)
 local function factor(p)
  return p:find('LEFT',1,true) and 0 or p:find('RIGHT',1,true) and 1 or .5,
   p:find('TOP',1,true) and 0 or p:find('BOTTOM',1,true) and 1 or .5
 end
 local ax,ay=factor(anchor);local fx,fy=factor(point)
 return rx+rw*ax+(x or 0)*scale-w*fx,ry+rh*ay-(y or 0)*scale-h*fy,w,h
end
function A:PositionDisabled(key)
 return key=='launcher' and self:LauncherDocked() or key~='auction' and self.workspaceAttached==key
end
function A:UpdatePositionEnabled(key)
 local r=records[key];if not r or not r.anchor.mover then return end
 local disabled=self:PositionDisabled(key)
 if disabled and E.CreatedMovers and E.CreatedMovers[r.name] and E.DisableMover then E:DisableMover(r.name)
 elseif not disabled and E.DisabledMovers and E.DisabledMovers[r.name] and E.EnableMover then E:EnableMover(r.name) end
end
function A:PositionLayer(r)
 local mover=r.anchor.mover;if not mover then return end
 if mover:IsShown() then
  if self:PositionDisabled(r.key) then mover:Hide();return end
  if r.target and not r.oldStrata then r.oldStrata=r.target:GetFrameStrata();r.target:SetFrameStrata('MEDIUM') end
  mover:SetFrameStrata('FULLSCREEN');GameTooltip:Hide()
  if not r.target or not r.target:IsShown() then
   if not r.preview then
    local f=CreateFrame('Frame',nil,r.anchor);r.preview=f
    f:SetAllPoints(r.anchor);self:UIFrame(f);f:EnableMouse(false)
    local text=f:CreateFontString(nil,'OVERLAY','GameFontNormal');self:UIFont(text,14,'gold')
    text:SetPoint('CENTER');text:SetText(self:L('Position preview - no game action','Elhelyezési előnézet - nincs játékművelet'));f.text=text
   end
   r.preview:Show()
  end
 else
  mover:SetFrameStrata('DIALOG')
  if r.oldStrata and r.target then
   r.target:SetFrameStrata(r.oldStrata)
   if r.key=='auction' and self.window then self.window:SetFrameStrata(r.oldStrata) end
   r.oldStrata=nil
  end
  if r.preview then r.preview:Hide() end
 end
end
function A:EnsurePosition(key,target,width,height)
 local r=records[key]
 if r then if target then r.target=target end;return r end
 if not E.CreateMover and key~='auction' then return end
 local frame=CreateFrame('Frame','MortoizesAuctionsPosition_'..key,UIParent)
 frame:SetClampedToScreen(true);frame:EnableMouse(false);frame:SetSize(width or 32,height or 32)
 if target then
  local x,y=self:UIRect(target);frame:SetPoint('TOPLEFT',UIParent,'TOPLEFT',x,-y)
 elseif key=='auction' then frame:SetPoint('TOPLEFT',UIParent,'TOPLEFT',16,-88)
 else frame:SetPoint('CENTER') end
 local title=labels[key] or {key,key}
 r={key=key,target=target,anchor=frame,name='MortoizesAuctions_'..key..'Mover',label="Auctions - "..self:L(unpack(title))}
 records[key]=r
 if E.CreateMover then
  local category='MAUC_'..key:upper()
  if E.ConfigModeLayouts and E.ConfigModeLocalizedStrings then
   local found;for _,value in ipairs(E.ConfigModeLayouts) do if value==category then found=true end end
   if not found then E.ConfigModeLayouts[#E.ConfigModeLayouts+1]=category end
   E.ConfigModeLocalizedStrings[category]=r.label
  end
  E:CreateMover(frame,r.name,r.label,true,nil,function()
   if key=='auction' then A:AnchorAuctionPosition() end
   if A.LayoutWorkspace then A:LayoutWorkspace() end
  end,'ALL,GENERAL,MAUC,'..category,function() return A:PositionDisabled(key) end,'mortoizesAuctions,layout')
  if frame.mover then
   frame.mover:HookScript('OnShow',function() A:PositionLayer(r) end)
   frame.mover:HookScript('OnHide',function() A:PositionLayer(r) end)
  end
 end
 return r
end
function A:SyncPositionSize(key,width,height)
 local r=records[key];if not r then return end
 r.anchor.dirtyWidth=width;r.anchor.dirtyHeight=height;r.anchor:SetSize(width,height)
 if r.anchor.mover then r.anchor.mover:SetSize(width,height) end
end
function A:BindPosition(key)
 local r=records[key]
 if not r or not r.target or self:PositionDisabled(key) or combat() then return end
 self:UpdatePositionEnabled(key)
 local scale=self:UIScale(r.target)
 self:SyncPositionSize(key,r.target:GetWidth()*scale,r.target:GetHeight()*scale)
 r.target:ClearAllPoints();r.target:SetPoint('TOPLEFT',r.anchor,'TOPLEFT',0,0)
end
function A:MovePosition(key)
 if combat() then return end
 if key=='auction' then self:EnsureAuctionPosition() end
 local r=records[key];if not r or not r.anchor.mover or self:PositionDisabled(key) then return end
 self:UpdatePositionEnabled(key)
 if E.ToggleMoveMode then E:ToggleMoveMode('MAUC_'..key:upper()) end
 if ElvUIMoverNudgeWindow then ElvUIMoverNudgeWindow:SetFrameStrata('FULLSCREEN_DIALOG') end
end
function A:CenterPosition(key)
 if combat() then return end
 if key=='auction' then self:EnsureAuctionPosition() end
 local r=records[key];if not r or self:PositionDisabled(key) then return end
 local f=r.anchor.mover or r.anchor
 f:ClearAllPoints();f:SetPoint('CENTER',UIParent,'CENTER',0,0)
 if r.anchor.mover and E.SaveMoverPosition then E:SaveMoverPosition(r.name) end
 if key=='auction' then self:AnchorAuctionPosition() end
 if self.LayoutWorkspace then self:LayoutWorkspace() end
end
function A:ResetPosition(key)
 if combat() then return end
 local r=records[key]
 if r and not self:PositionDisabled(key) and E.ResetMovers then E:ResetMovers(r.label) end
end
function A:BeginPositionDrag(key)
 local r=records[key]
 if combat() or not r or not r.anchor.mover or self:PositionDisabled(key) then return false end
 if not ElvUIMoverNudgeWindow and E.CreateMoverPopup then E:CreateMoverPopup() end
 if not ElvUIMoverNudgeWindow then return false end
 ElvUIMoverNudgeWindow:SetFrameStrata('FULLSCREEN_DIALOG')
 local mover=r.anchor.mover;local fn=mover:GetScript('OnDragStart')
 if fn then
  if E.AssignFrameToNudge then E.AssignFrameToNudge(mover) end
  fn(mover);r.dragging=true;return true
 end
end
function A:EndPositionDrag(key)
 local r=records[key];if not r or not r.dragging then return end
 if combat() then r.pendingStop=true;return end
 local fn=r.anchor.mover:GetScript('OnDragStop');if fn then fn(r.anchor.mover) end
 r.dragging=nil;r.pendingStop=nil
end
function A:EnsureAuctionPosition()
 local scale=self.db.settings.scale or math.min(1,(UIParent:GetWidth()-30)/880,(UIParent:GetHeight()-30)/640)
 local r=self:EnsurePosition('auction',nil,880*scale,640*scale)
 r.target=self.auctionHost
 self:SyncPositionSize('auction',880*scale,640*scale)
 return r
end
function A:AnchorAuctionPosition()
 if combat() then self.pendingUIPosition=true;return end
 local host=self.auctionHost;if not host or not self.ah or self.anchoringAuction then return end
 self.anchoringAuction=true
 local r=self:EnsureAuctionPosition()
 host:ClearAllPoints();host:SetPoint('TOPLEFT',r.anchor,'TOPLEFT',0,0)
 self.anchoringAuction=nil
end
function A:InstallAuctionPosition()
 local host=self.auctionHost;if not host or host.maucPositionHook then return end
 host.maucPositionHook=true
 hooksecurefunc(host,'SetPoint',function() A:AnchorAuctionPosition() end)
end
function A:InitUIPositions()
 self:EnsureAuctionPosition();self:InstallAuctionPosition()
 if E.SetMoversPositions and not self.uiProfileHook then
  self.uiProfileHook=true
  hooksecurefunc(E,'SetMoversPositions',function()
   if combat() then A.pendingUIPosition=true;return end
   for key in pairs(records) do A:UpdatePositionEnabled(key);if key~='auction' then A:BindPosition(key) end end
   A:AnchorAuctionPosition();if A.LayoutWorkspace then A:LayoutWorkspace() end
  end)
 end
 if self.uiPositionDriver then return end
 local driver=CreateFrame('Frame');self.uiPositionDriver=driver
 driver:SetScript('OnUpdate',function(_,elapsed)
  driver.elapsed=(driver.elapsed or 0)+elapsed;if driver.elapsed<.2 then return end;driver.elapsed=0
  if combat() then return end
  for key,r in pairs(records) do
   if r.pendingStop then A:EndPositionDrag(key) end
   if r.target and r.target:IsShown() then
    local scale=A:UIScale(r.target);local w,h=r.target:GetWidth()*scale,r.target:GetHeight()*scale
    if r.anchor:GetWidth()~=w or r.anchor:GetHeight()~=h then A:SyncPositionSize(key,w,h) end
   end
  end
  if A.SyncLauncherPosition then A:SyncLauncherPosition() end
  if A.pendingUIPosition then A.pendingUIPosition=nil;A:AnchorAuctionPosition() end
  if A.WorkspaceTick then A:WorkspaceTick() end
 end)
end
