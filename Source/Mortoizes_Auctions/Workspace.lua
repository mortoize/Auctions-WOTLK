local A=MortoizesAuctions
local E=ElvUI[1]
local fields={recipes='recipePicker',guide='professionGuide',disenchant='disenchantWindow'}
local renders={recipes='RenderRecipePicker',guide='RenderProfessionGuide',disenchant='RenderDisenchant'}
local originalPlace=A.PlaceWorkshop
local function combat() return InCombatLockdown and InCombatLockdown() end
local function detached(key) return A.db.settings.companionDetached and A.db.settings.companionDetached[key] end
function A:WantsToolAttached(key) return self.db.settings.companionAuto~=false and not detached(key) end
function A:SetCompanionAuto(value)
 self.db.settings.companionAuto=value
 if combat() then self.pendingWorkspace={action='auto',value=value};return end
 local key=self.workspaceAttached or self.workspaceActiveKey
 local f=key and self:ToolFrame(key)
 if not value and self.workspaceAttached then self.workspaceAttached=nil;self:UpdatePositionEnabled(key);self:BindPosition(key)
 elseif value and f and f:IsShown() then self:PresentTool(key,f.workspaceOrigin) end
 self:RefreshToolButtons()
end
function A:ToolFrame(key) return self[fields[key]] end
function A:QueueToolOpen(pending,origin)
 pending.origin=origin or (self.ah and 'auction' or 'launcher')
 if pending.origin=='auction' then pending.auctionSession=self.auctionSession end
 if pending.key=='recipes' and not origin and self.liveWorkshop then pending.trade=self.liveWorkshop end
 self.pendingWorkspace=pending
end
function A:HideToolPresentation(f)
 self.changingTools=true;f:Hide();self.changingTools=nil
end
function A:PlaceWorkshop(f)
 if self.ah and self.auctionHost then
  self.placingWorkshop=true;self:StopWorkshopDrag(f);self:WorkshopAppearance(f)
  f:SetParent(UIParent);f:SetFrameStrata('DIALOG')
  if self.liveProfessionFrame and self.liveProfessionFrame:IsShown() then HideUIPanel(self.liveProfessionFrame) end
  self.placingWorkshop=nil;return true
 end
 local ok=originalPlace(self,f)
 if ok and self.uiPositions.recipes then self:BindPosition('recipes') end
 return ok
end
function A:RegisterTool(key,f)
 if f.workspaceReady then return end
 f.workspaceReady=true
 self:EnsurePosition(key,f,f:GetWidth()*self:UIScale(f),f:GetHeight()*self:UIScale(f))
 -- Normal panel dragging is locked when native ElvUI movers are available.
 if E.CreateMover then
  f:SetScript('OnDragStart',nil);f:SetScript('OnDragStop',nil)
 end
 f:HookScript('OnHide',function()
  if A.workspaceAttached==key and not A.changingTools and not A.configWorkshop then
   A.workspaceAttached=nil;A:UpdatePositionEnabled(key)
  end
 end)
 local x=key=='recipes' and 660 or 706
 local b=self.BrowseWidgets.button(f,'',x,key=='recipes' and -6 or -8,24,function(_,button)
  if button=='RightButton' then A:DetachTool(key,true) else A:SetToolAttached(key,not A:WantsToolAttached(key)) end
 end)
 b:RegisterForClicks('LeftButtonUp','RightButtonUp');f.attachButton=b
 local icon=b:CreateTexture(nil,'ARTWORK');icon:SetPoint('TOPLEFT',4,-4);icon:SetPoint('BOTTOMRIGHT',-4,4);b.icon=icon
 b:SetScript('OnEnter',function()
  GameTooltip:SetOwner(b,'ANCHOR_TOP');GameTooltip:SetText(A:L('Companion window','Kísérőablak'))
  GameTooltip:AddLine(A:WantsToolAttached(key) and A:L('Left: detach','Bal: leválasztás') or A:L('Left: attach to the auction house','Bal: csatolás az aukciós házhoz'),1,1,1)
  GameTooltip:AddLine(A:L('Right: detach and move with ElvUI','Jobb: leválasztás és ElvUI mozgató'),1,1,1);GameTooltip:Show()
 end);b:SetScript('OnLeave',function() GameTooltip:Hide() end)
end
function A:DetachTool(key,move)
 if combat() then self.pendingWorkspace={action='detach',key=key,move=move};return end
 self.db.settings.companionDetached=self.db.settings.companionDetached or {};self.db.settings.companionDetached[key]=true
 if self.workspaceAttached==key then self.workspaceAttached=nil end
 self:UpdatePositionEnabled(key)
 local f=self:ToolFrame(key)
 if f then
  if key=='recipes' then self:PlaceWorkshop(f) else f:SetParent(UIParent) end
  self:BindPosition(key)
 end
 self:RefreshToolButtons();if move then self:MovePosition(key) end
end
function A:SetToolAttached(key,attach)
 if not attach then return self:DetachTool(key) end
 if combat() then self.pendingWorkspace={action='attach',key=key};return end
 self.db.settings.companionAuto=true
 self.db.settings.companionDetached=self.db.settings.companionDetached or {};self.db.settings.companionDetached[key]=nil
 local f=self:ToolFrame(key)
 if f and f:IsShown() then self:PresentTool(key,f.workspaceOrigin or 'launcher') end
 self:RefreshToolButtons()
end
function A:RefreshToolButtons()
 for key in pairs(fields) do
  local f=self:ToolFrame(key)
  if f and f.attachButton then f.attachButton.icon:SetTexture('Interface\\AddOns\\Mortoizes_Auctions\\Textures\\'..(self:WantsToolAttached(key) and 'attached' or 'detached')..'.tga') end
 end
end
function A:PresentTool(key,origin)
 local f=self:ToolFrame(key);if not f or not f:IsShown() then return end
 self:RegisterTool(key,f);f.workspaceOrigin=origin or (self.ah and 'auction' or 'launcher')
 self.workspaceActiveKey=key
 if self.ah and self.auctionHost and self.db.settings.companionAuto~=false and not detached(key) then
  local old=self.workspaceAttached
  if old and old~=key then
   local previous=self:ToolFrame(old);if previous then self:HideToolPresentation(previous) end
   self.workspaceAttached=nil;self:UpdatePositionEnabled(old)
  end
  self.workspaceAttached=key
  f:SetParent(UIParent);f:SetFrameStrata('DIALOG')
  self:UpdatePositionEnabled(key);self:LayoutWorkspace()
 else
  if self.workspaceAttached==key then self.workspaceAttached=nil end
  self:UpdatePositionEnabled(key);self:BindPosition(key)
 end
 self:RefreshToolButtons();if f.Raise then f:Raise() end
end
function A:LayoutWorkspace()
 if combat() then self.pendingUIPosition=true;return end
 local key=self.workspaceAttached;local f=key and self:ToolFrame(key)
 if not f or not f:IsShown() or not self.ah or not self.auctionHost then return end
 local x,y,w,h=self:UIRect(self.auctionHost)
 local scale=self:UIScale(f);local fw,fh=f:GetWidth()*scale,f:GetHeight()*scale
 local sw,sh=UIParent:GetWidth(),UIParent:GetHeight();local gap,margin=8,8
 local side='floating';local px
 if x+w+gap+fw<=sw-margin then px=x+w+gap;side='right'
 elseif x-gap-fw>=margin then px=x-gap-fw;side='left'
 else px=(sw-fw)/2 end
 local py=math.max(margin,math.min(y,sh-fh-margin))
 px=math.max(margin,math.min(px,sw-fw-margin))
 f:ClearAllPoints();f:SetPoint('TOPLEFT',UIParent,'TOPLEFT',px/scale,-py/scale)
 self.workspaceSide=side;self.workspaceSignature=table.concat({x,y,w,h,fw,fh,sw,sh},':')
end
function A:WorkspaceTick()
 if combat() then return end
 if self.pendingWorkspaceClose then
  local key=self.pendingWorkspaceClose;self.pendingWorkspaceClose=nil;self:WorkspaceAHClosed(key)
 end
 local pending=self.pendingWorkspace
 if pending then
  self.pendingWorkspace=nil
  if pending.origin=='auction' and (not self.ah or pending.auctionSession~=self.auctionSession) then pending=nil end
  if pending and pending.trade and pending.trade~=self.liveWorkshop then pending=nil end
 end
 if pending then
  if pending.action=='open' then self:OpenTool(pending.key,pending.origin)
  elseif pending.action=='show' then self.toolOpenOrigin=pending.origin;self[pending.method](self,unpack(pending.args));self.toolOpenOrigin=nil
  elseif pending.action=='auto' then self:SetCompanionAuto(pending.value)
  elseif pending.action=='attach' then self:SetToolAttached(pending.key,true)
  else self:DetachTool(pending.key,pending.move) end
 end
 local key=self.workspaceAttached;local f=key and self:ToolFrame(key)
 if f and f:IsShown() and self.ah and self.auctionHost then
  local x,y,w,h=self:UIRect(self.auctionHost);local s=self:UIScale(f)
  local signature=table.concat({x,y,w,h,f:GetWidth()*s,f:GetHeight()*s,UIParent:GetWidth(),UIParent:GetHeight()},':')
  if signature~=self.workspaceSignature then self:LayoutWorkspace() end
 end
end
function A:WorkspaceAHClosed(closingKey)
 local key=closingKey or self.workspaceAttached;local f=key and self:ToolFrame(key)
 if not key then return end
 if combat() then self.pendingWorkspaceClose=key;return end
 if closingKey and self.ah then self:LayoutWorkspace();return end
 self.workspaceAttached=nil
 if key then self:UpdatePositionEnabled(key) end
 if f then
  if f.workspaceOrigin=='auction' then self:HideToolPresentation(f)
  else
   -- Stay outside the native panel manager while it is already closing AH.
   f:SetParent(UIParent);self:BindPosition(key)
  end
 end
end
function A:OpenTool(key,origin)
 if combat() then self:QueueToolOpen({action='open',key=key},origin);return end
 local f=self:ToolFrame(key)
 if f then
  if key=='recipes' then
   if self.CaptureSkilletRecipes then self:CaptureSkilletRecipes() end
   self:RequestKnownRecipes()
   local catalog=self:RecipeCatalog()
   if next(catalog) then
    f.catalog=catalog
    if not catalog[f.profession.value] then f.profession:SetValue(self:SortedKeys(catalog)[1]);f.selectedIndex=nil;f.offset=0 end
   end
   if not self:PlaceWorkshop(f) then return end
  elseif key=='guide' then f.farmCache=nil end
  f:Show();self[renders[key]](self);self:PresentTool(key,origin)
  if key=='recipes' then self:WatchWorkshopOptions() end
 else
  self.toolOpenOrigin=origin
  if key=='recipes' then self:ShowRecipePicker() elseif key=='guide' then self:ShowProfessionGuide() else self:ShowDisenchant() end
  self.toolOpenOrigin=nil
 end
end
function A:ToggleTool(key,origin)
 local f=self:ToolFrame(key)
 if f and f:IsShown() and not combat() then f:Hide() else self:OpenTool(key,origin) end
end
for _,row in ipairs({{'recipes','ShowRecipePicker'},{'guide','ShowProfessionGuide'},{'guide','ShowProfessionGuideFromAH'},{'disenchant','ShowDisenchant'}}) do
 local key,method=row[1],row[2];local original=A[method]
 A[method]=function(self,...)
  if combat() then self:QueueToolOpen({action='show',key=key,method=method,args={...}},self.toolOpenOrigin);return end
  original(self,...);self:PresentTool(key,self.toolOpenOrigin)
 end
end
