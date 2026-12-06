local A=MortoizesAuctions
local E=ElvUI[1]
function A:ToggleDisenchant()
 self:ToggleTool('disenchant','launcher')
end
function A:BagLauncherEnabled()
 local cfg=self:DEConfig()
 if cfg.showBagLauncher==nil then cfg.showBagLauncher=cfg.launcher=='bags' or cfg.launcher=='both' end
 return cfg.showBagLauncher
end
local function rightAnchor(edit)
 for i=edit:GetNumPoints(),1,-1 do
  local point,relative,relativePoint,x,y=edit:GetPoint(i)
  if point=='RIGHT' then return {point,relative,relativePoint,x,y} end
 end
end
local function restoreSearch(button)
 local bag=button:GetParent();local edit=bag and bag.editBox
 local current=edit and rightAnchor(edit)
 if current and current[2]==button and bag.maucDEOriginalRight then edit:SetPoint(unpack(bag.maucDEOriginalRight)) end
 if bag then bag.maucDEOriginalRight=nil end
end
function A:UpdateDELaunchers()
 if InCombatLockdown and InCombatLockdown() then self.pendingDELaunchers=true;return end
 self.pendingDELaunchers=nil
 local bags=E:GetModule('Bags',true)
 if bags and type(bags.Layout)=='function' and not self.deBagHook then
  self.deBagHook=true;hooksecurefunc(bags,'Layout',function() A:UpdateDELaunchers() end)
 end
 local bag=bags and bags.BagFrame or _G.ElvUI_ContainerFrame
 if E.private and E.private.bags and E.private.bags.enable==false then bag=nil end
 local available=bag and bag.vendorGraysButton and bag.editBox and bag.editBox.GetNumPoints
 local wanted=self:BagLauncherEnabled()
 local button=self.deBagButton
 if available and wanted then
  if not button then
   button=CreateFrame('Button','MortoizesAuctionsBagDisenchant',bag);self.deBagButton=button
   E:GetModule('Skins'):HandleButton(button);button:EnableMouse(true)
   local icon=button:CreateTexture(nil,'ARTWORK');icon:SetPoint('TOPLEFT',2,-2);icon:SetPoint('BOTTOMRIGHT',-2,2)
   icon:SetTexture('Interface\\Icons\\INV_Enchant_Disenchant');icon:SetTexCoord(.08,.92,.08,.92)
   button:SetScript('OnClick',function() A:ToggleDisenchant() end)
   button:SetScript('OnEnter',function(s) GameTooltip:SetOwner(s,'ANCHOR_TOP');GameTooltip:AddLine(A:L('Auctions - Disenchant','Auctions - Bontás'));GameTooltip:Show() end)
   button:SetScript('OnLeave',function() GameTooltip:Hide() end)
  end
  if button:GetParent()~=bag then restoreSearch(button);button:SetParent(bag) end
  local old=rightAnchor(bag.editBox)
  if old and old[2]~=button then bag.maucDEOriginalRight=old end
  button:SetSize(bag.vendorGraysButton:GetWidth(),bag.vendorGraysButton:GetHeight())
  button:ClearAllPoints();button:SetPoint('RIGHT',bag.vendorGraysButton,'LEFT',-5,0)
  button:SetFrameLevel(math.max(bag:GetFrameLevel()+3,bag.vendorGraysButton:GetFrameLevel()+1))
  bag.editBox:SetPoint('RIGHT',button,'LEFT',-5,0);button:Show()
 elseif button then
  button:Hide()
  restoreSearch(button)
 end
 self.deBagLauncherUnavailable=wanted and not available or nil
 self:SyncLauncherPosition()
end
