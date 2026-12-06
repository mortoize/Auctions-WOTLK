local A=MortoizesAuctions
local E=ElvUI[1]
local wrapped={}
local covered={}
local watched={}

function A:OpenWorkshopProfession()
 if not self.initialized or not GetTradeSkillLine or (IsTradeSkillLinked and IsTradeSkillLinked()) then return end
 return self:NativeProfessionName(GetTradeSkillLine())
end
local function ownTrainer()
 return A.initialized and IsTradeskillTrainer and IsTradeskillTrainer() and GetNumTrainerServices and BuyTrainerService
end

-- A native OnHide closes the underlying trade. Suppress the show function
-- before it enters the UIPanel manager. Keep native loaders and CLOSE events.
local function gate(object,key,owns)
 local original=object and object[key]
 if type(original)~='function' or original==wrapped[key] then return end
 object[key]=function(...)
  if owns() then return end
  return original(...)
 end
 wrapped[key]=object[key]
end

-- An already visible linked frame, or an addon calling ShowUIPanel directly,
-- can bypass the normal presenter. Silence its artwork AND its hit targets
-- while keeping its OnHide and trade/cast lifecycle intact.
local function muteInput(frame,state)
 if frame.IsMouseEnabled and frame:IsMouseEnabled() and not (InCombatLockdown and InCombatLockdown() and frame.IsProtected and frame:IsProtected()) then
  state.mouse[frame]=true;frame:EnableMouse(false)
 end
 for _,child in ipairs({frame:GetChildren()}) do muteInput(child,state) end
end
local function cover(frame,kind)
 if not frame:IsShown() then return end
 local state=covered[frame]
 if not state then
  state={kind=kind,alpha=frame:GetAlpha(),mouse={}};covered[frame]=state
 end
 frame:SetAlpha(0);muteInput(frame,state)
end
local function restore(kind)
 for frame,state in pairs(covered) do
  if state.kind==kind then
   frame:SetAlpha(state.alpha)
   for child in pairs(state.mouse) do
    if not (InCombatLockdown and InCombatLockdown() and child.IsProtected and child:IsProtected()) then
     child:EnableMouse(true);state.mouse[child]=nil
    end
   end
   if not next(state.mouse) then covered[frame]=nil end
  end
 end
end
local function watch(frame,kind,owns)
 if not frame then return end
 if not watched[frame] then
  watched[frame]=true
  frame:HookScript('OnShow',function(s) if owns() then cover(s,kind) end end)
 end
 if owns() and frame:IsShown() then cover(frame,kind) end
end
function A:InstallProfessionPresenters()
 gate(_G,'TradeSkillFrame_Show',function() return A:OpenWorkshopProfession() end)
 gate(_G,'ClassTrainerFrame_Show',ownTrainer)
 if Skillet then
  gate(Skillet,'ShowTradeSkillWindow',function()
   if not A:OpenWorkshopProfession() then return false end
   -- r167's deferred data updates also use controls initialized by creation.
   if SkilletFrame and not Skillet.tradeSkillFrame and Skillet.CreateTradeSkillWindow then
    Skillet.tradeSkillFrame=Skillet:CreateTradeSkillWindow()
   end
   return true
  end)
 end
 local function trade() return A:OpenWorkshopProfession() end
 watch(TradeSkillFrame,'trade',trade)
 watch(SkilletFrame,'trade',trade)
 if Skillet then watch(Skillet.tradeSkillFrame,'trade',trade) end
 watch(ClassTrainerFrame,'trainer',ownTrainer)
end
function A:ReleaseTrainerPresentation()
 restore('trainer')
end
local function restoreWorkshopPosition(f)
 local pos=A.db.settings.workshopPosition
 if type(pos)~='table' or type(pos.x)~='number' or type(pos.y)~='number' then return end
 local scale=UIParent:GetEffectiveScale()/f:GetEffectiveScale()
 f:ClearAllPoints()
 f:SetPoint('CENTER',UIParent,'CENTER',pos.x*UIParent:GetWidth()*scale,pos.y*UIParent:GetHeight()*scale)
end

function A:StopWorkshopDrag(f)
 if not f.draggingWorkshop then return end
 f.draggingWorkshop=nil
 -- Read the drop point before StopMovingOrSizing can reattach to the original panel.
 local x,y=f:GetCenter()
 f:StopMovingOrSizing()
 f:SetUserPlaced(false)
 if x and y then
  local cx,cy=UIParent:GetCenter()
  local scale=f:GetEffectiveScale()/UIParent:GetEffectiveScale()
  self.db.settings.workshopPosition={x=(x*scale-cx)/UIParent:GetWidth(),y=(y*scale-cy)/UIParent:GetHeight()}
 end
 restoreWorkshopPosition(f)
end

function A:PlaceWorkshop(f)
 self.placingWorkshop=true
 self:StopWorkshopDrag(f)
 f:ClearAllPoints()
 self:WorkshopAppearance(f)
 local host=self.liveProfessionFrame
 local occupied=false
 for frame,state in pairs(covered) do
  if state.kind=='trade' and frame:IsShown() then occupied=true;break end
 end
 if self.liveWorkshop and not occupied and UIPanelWindows and ShowUIPanel then
  if not host then
   host=CreateFrame('Frame','MortoizesAuctionsProfessionFrame',UIParent)
   self.liveProfessionFrame=host;host:Hide();host:SetFrameStrata('HIGH');host:SetClampedToScreen(true)
   UIPanelWindows[host:GetName()]={area='left',pushable=3}
   host:SetScript('OnHide',function(panel)
    if A.placingWorkshop then return end
    A:WorkshopClosedByPlayer()
    local picker=A.recipePicker
    if picker and picker:GetParent()==panel and picker:IsShown() then picker:Hide() end
   end)
  end
  local scale=f:GetScale();host:SetSize(f:GetWidth()*scale,f:GetHeight()*scale)
  f:SetParent(host);f:SetPoint('TOPLEFT',host,'TOPLEFT');f:SetFrameStrata('HIGH')
  f:SetFrameLevel(host:GetFrameLevel()+2)
  if not self.configWorkshop then
   ShowUIPanel(host)
   if not host:IsShown() then
    -- Match the native ShowFailed lifecycle when another UIPanel owns the screen.
    self.placingWorkshop=nil;self:WorkshopClosedByPlayer();f:Hide()
    return false
   end
  end
 elseif self.liveWorkshop then
  f:SetParent(UIParent);f:SetPoint('TOPLEFT',UIParent,'TOPLEFT',16,-88);f:SetFrameStrata('HIGH')
 elseif self.ah and self.window then
  f:SetParent(self.window);f:SetPoint('CENTER',UIParent,'CENTER');f:SetFrameStrata('DIALOG')
  f:SetFrameLevel(self.window:GetFrameLevel()+40)
 else
  f:SetParent(UIParent);f:SetPoint('CENTER');f:SetFrameStrata('DIALOG')
 end
 -- The host keeps its UIPanel slot and close lifecycle. Only the visible
 -- browser follows the saved screen anchor when Blizzard repositions that slot.
 restoreWorkshopPosition(f)
 self:RepairFrameLevels(f);self.placingWorkshop=nil;return true
end
function A:EndWorkshopSession()
 local owned=self.liveWorkshop
 self.liveWorkshop=nil
 if owned then
  self.configWorkshop=nil
  local f=self.recipePicker
  if f and f:IsShown() then f:Hide() end
  if self.liveProfessionFrame and self.liveProfessionFrame:IsShown() then HideUIPanel(self.liveProfessionFrame) end
 end
 restore('trade')
end
function A:WorkshopClosedByPlayer()
 if self.liveWorkshop and not self.configWorkshop and not self.placingWorkshop and not self.changingTools then
  self.liveWorkshop=nil;self:CancelWorkshopOpening()
  if self.liveProfessionFrame and self.liveProfessionFrame:IsShown() then HideUIPanel(self.liveProfessionFrame) end
  if self:OpenWorkshopProfession() and CloseTradeSkill then CloseTradeSkill() end
 end
end

function A:WatchWorkshopOptions()
 local dialog=E.Libs and E.Libs.AceConfigDialog
 local widget=dialog and dialog.OpenFrames and dialog.OpenFrames.ElvUI
 local config=widget and widget.frame
 local f=self.recipePicker
 if not config or not config:IsShown() or not f or not f:IsShown() then return end
 if not config.maucWorkshopReturn then
  config.maucWorkshopReturn=true
  config:HookScript('OnHide',function(frame)
   if A.configWorkshop~=frame then return end
   A.configWorkshop=nil
   if A.liveWorkshop or f:GetParent()==UIParent or f:GetParent():IsShown() then
    if A:PlaceWorkshop(f) then f:Show();A:RenderRecipePicker() end
   end
  end)
 end
 self.configWorkshop=config;f:Hide()
 if self.liveProfessionFrame and self.liveProfessionFrame:IsShown() then HideUIPanel(self.liveProfessionFrame) end
end

local loader=CreateFrame('Frame')
loader:RegisterEvent('ADDON_LOADED');loader:RegisterEvent('PLAYER_LOGIN');loader:RegisterEvent('PLAYER_REGEN_ENABLED')
loader:SetScript('OnEvent',function(_,event,name)
 if event=='PLAYER_REGEN_ENABLED' then
  if not A:OpenWorkshopProfession() then restore('trade') end
  if not ownTrainer() then restore('trainer') end
 elseif event=='PLAYER_LOGIN' or name=='Blizzard_TradeSkillUI' or name=='Blizzard_TrainerUI' or name=='Skillet' then
  A:InstallProfessionPresenters()
 end
end)
