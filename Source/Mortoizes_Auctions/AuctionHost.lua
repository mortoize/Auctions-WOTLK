local A=MortoizesAuctions
-- Keep the actual Blizzard UIPanel and its OnHide/CloseAuctionHouse lifecycle.
-- Replace its content, never hide the host merely to conceal the default UI.
function A:InstallAuctionHost()
 local host=AuctionFrame
 if not host or self.auctionHost==host then return end
 self.auctionHost=host
 if self.InstallAuctionPosition then self:InstallAuctionPosition() end
 host:HookScript('OnShow',function()
  A.ah=true; A.marketKey=A:MarketKey()
  A:ShowWindow('Buy')
 end)
 host:HookScript('OnHide',function()
  if A.window then A.window:Hide() end
  if A.confirm then A.confirm.action=nil; A.confirm:Hide() end
  A:Event('AUCTION_HOUSE_CLOSED')
 end)
end
function A:AttachAuctionContent()
 local host=self.auctionHost; local f=self.window
 if not host or not f then return end
 self.attached=true
 f:SetParent(host); f:ClearAllPoints(); f:SetPoint('TOPLEFT',host,'TOPLEFT',0,0)
 f:SetScale(1); f:SetFrameStrata(host:GetFrameStrata()); f:SetFrameLevel(host:GetFrameLevel()+10)
 self:RepairFrameLevels(f)
 host:SetSize(880,640); host:SetMovable(true); host:SetClampedToScreen(true)
 local scale=self.db.settings.scale or math.min(1,(UIParent:GetWidth()-30)/880,(UIParent:GetHeight()-30)/640)
 host:SetScale(scale)
 self:AnchorAuctionPosition()
 host:SetAttribute('UIPanelLayout-width',880); host:SetAttribute('UIPanelLayout-height',640)
 if UIPanelWindows and UIPanelWindows.AuctionFrame then UIPanelWindows.AuctionFrame.width=880; UIPanelWindows.AuctionFrame.height=640 end
 -- Direct children include native tabs, panels and the ElvUI-created backdrop.
 -- Do not reparent them: native event handlers retain their original references.
 for _,child in ipairs({host:GetChildren()}) do
  if child~=f then
   if not child.maucHidden then
    child.maucHidden=true
    child:HookScript('OnShow',function(s) if A.attached then s:Hide() end end)
   end
   child:Hide()
  end
 end
 for _,region in ipairs({host:GetRegions()}) do region:Hide() end
end
function A:CloseWindow()
 if self.auctionHost and self.auctionHost:IsShown() then
  HideUIPanel(self.auctionHost)
 elseif self.window then self.window:Hide() end
end
function A:SyncAuctionTab(view)
 -- The legacy client needs this state for sell-slot / bag interactions.
 if SetAuctionsTabShowing then SetAuctionsTabShowing(view=='Sell') end
 if self.auctionHost then self.auctionHost.type=view=='Sell' and 'owner' or view=='Owned' and 'owner' or 'list' end
end
