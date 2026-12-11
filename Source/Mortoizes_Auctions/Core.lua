local E = ElvUI and ElvUI[1]
if not E then return end
local A = E:NewModule('MortoizesAuctions')
E.MortoizesAuctions = A
MortoizesAuctions = A
A.version = '0.2.5-RC1'
A.title = "|cff76b8e7Mortoize's|r |cffd7b56dAuctions|r"
A.jobs, A.debugLog = {}, {}
A.limits = {items=12000, points=120000, markets=12, rows=5000, bins=48000, logs=10000, pending=200, lists=50, listItems=500, rules=2000, characters=64, aggregates=1536, diagnostics=200}
A.defaults = {browsePriceBasis='average',professionFarm=true,professionVendor=false,professionRefreshMinutes=10,language='huHU', scanMode='pages', days=30, staleDays=90, ledgerDays=90, months=12, autoOpen=true, tooltip=true, market='auto', budget=2, bidDiscount=10, undercut=1, duration=2, stack=20, keep=0, minimum=0, normal=0, maximum=0, below='skip', absent='normal', percent=false}
function A:L(en,hu) return self.db and self.db.settings.language=='huHU' and hu or en end
function A:SetLanguage(language)
 if language~='huHU' and language~='enUS' then return end
 if self.scan or self.trade or self.jobs.commit then
  if self.languageChoice then self.languageChoice:SetValue(self.db.settings.language) end
  return self:Notify(self:L('Finish the current scan or trade before changing language.','Nyelvváltás előtt fejezd be a scant vagy a kereskedést.'))
 end
 self.db.settings.language=language
 ReloadUI()
end
function A:Now() return time() end
function A:Count(t) local n=0; for _ in pairs(t or {}) do n=n+1 end; return n end
function A:Keys(t) local keys={}; for k in pairs(t or {}) do keys[#keys+1]=k end; return keys end
function A:Copy(t) if type(t)~='table' then return t end; local r={}; for k,v in pairs(t) do r[k]=self:Copy(v) end; return r end
function A:Money(n) if n==nil then return '—' end; n=math.floor(n); return string.format('%dg %02ds %02dc',math.floor(n/10000),math.floor(n/100)%100,n%100) end
-- Gold inputs use silver precision. Floor automatic quotes so rounding cannot
-- silently raise an undercut above the compared offer.
function A:GoldInput(copper) return string.format('%.2f',math.floor((copper or 0)/100+0.000001)/100) end
function A:ParseMoney(s)
 s=tostring(s or ''):gsub(',','.'); local n=tonumber(s)
 if not n or n~=n or n<0 or n>200000 then return nil end
 return math.floor(n*10000+0.5)
end
function A:Integer(v,lo,hi) v=tonumber(v); if not v or v~=v or v==math.huge then return nil end; v=math.floor(v); if v<lo or v>hi then return nil end; return v end
function A:Trace(kind,text)
 local d=self.debugLog; d[#d+1]={self:Now(),kind,tostring(text):sub(1,200)}
 if #d>self.limits.diagnostics then table.remove(d,1) end
end
function A:Notify(text) self.status=self:TextToken(text); E:Print(self.title..': '..self.status); self:Dirty() end
function A:Dirty() self.dirty=true; if self.driver then self.driver:Show() end end
function A:Job(key,fn)
 if type(fn)~='function' then coroutine.create(fn) end
 if key=='bags' and self.jobs[key] then self.bagsJobPending=fn
 else
  self.jobs[key]=coroutine.create(fn)
  self.jobQueue=self.jobQueue or {};self.jobQueued=self.jobQueued or {}
  if not self.jobQueued[key] then self.jobQueue[#self.jobQueue+1]=key;self.jobQueued[key]=true end
 end
 if self.driver then self.driver:Show() end
end
function A:Yield() coroutine.yield() end
function A:Key(link)
 if type(link)=='number' then return tostring(link) end
 if type(link)~='string' then return nil end
 local raw=link:match('item:([%-:%d]+)'); if not raw then return nil end
 local t={}; for part in (raw..':'):gmatch('(.-):') do t[#t+1]=tonumber(part) or 0 end
 if not t[1] or t[1]<=0 then return nil end
 -- Keep all observed modifiers; viewer level (field 9) is not item identity.
 local factor=t[7] and t[7]<0 and ((t[8] or 0)%65536) or 0
 if (t[2] or 0)==0 and (t[3] or 0)==0 and (t[4] or 0)==0 and (t[5] or 0)==0 and (t[6] or 0)==0 and (t[7] or 0)==0 then return tostring(t[1]) end
 return table.concat({t[1],t[2] or 0,t[3] or 0,t[4] or 0,t[5] or 0,t[6] or 0,t[7] or 0,factor},':')
end
function A:ItemLink(key) if not key then return end; return select(2,GetItemInfo('item:'..tostring(key))) end
function A:Changed() self.revision=(self.revision or 0)+1; self:Dirty() end
function A:Character() return GetRealmName()..'/'..UnitName('player') end
function A:MarketKey()
 local mode=self.db.settings.market
 if mode=='auto' then
  local rate=GetAuctionHouseDepositRate and GetAuctionHouseDepositRate()
  mode=rate and rate>0.1 and 'Neutral' or UnitFactionGroup('player')
 end
 return GetRealmName()..'/'..(mode or 'Unknown')
end
function A:CanTrade(procurement)
 if self.procurement and procurement~=self.procurement then return false,self:L('Acquisition is active. Stop it first.','Beszerzés fut. Előbb állítsd le.') end
 if not self.ah then return false,self:L('Open the auction house first.','Előbb nyisd meg az aukciósházat.') end
 if InCombatLockdown and InCombatLockdown() then return false,self:L('Unavailable in combat.','Harc közben nem elérhető.') end
 if self.trade then return false,self:L('A transaction is awaiting confirmation.','Egy művelet visszaigazolásra vár.') end
 return true
end
function A:Tick(elapsed)
 if self.ListPricingTick then self:ListPricingTick() end
 if self.MarketWatchTick then self:MarketWatchTick() end
 if self.BrowserTick then self:BrowserTick() end
 if self.scan then self:ScanTick(); if not self.progressDrawAt or GetTime()>=self.progressDrawAt then self.progressDrawAt=GetTime()+.25; self:Dirty() end end
 if self.trade then self:TradeTick() end
 if self.OfferPageTick then self:OfferPageTick() end
 if self.mailOpen and self.mailDue and GetTime()>=self.mailDue then self.mailDue=nil; self:ReadMail() end
 local start=debugprofilestop and debugprofilestop() or GetTime()*1000
 local ready,queued={},{}
 for _,key in ipairs(self.jobQueue or {}) do if self.jobs[key] and not queued[key] then ready[#ready+1]=key;queued[key]=true end end
 -- Retain compatibility with native consumers that cancel/insert jobs directly.
 for key in pairs(self.jobs) do if not queued[key] then ready[#ready+1]=key;queued[key]=true end end
 self.jobQueue,self.jobQueued=ready,queued
 if not self.jobs.bags then self.bagsJobPending=nil end
 local count=#ready
 for n=1,count do
  local key=table.remove(ready,1);queued[key]=nil
  local co=self.jobs[key]
  if co then
   local ok,err=coroutine.resume(co)
   if not ok or coroutine.status(co)=='dead' then
    if self.jobs[key]==co then
     self.jobs[key]=nil
     if key=='bags' and self.bagsJobPending then local pending=self.bagsJobPending;self.bagsJobPending=nil;self:Job(key,pending) end
    end
    if not ok then self:Trace('job-error',err);self:Notify(err) end
   end
  end
  if self.jobs[key] and not queued[key] then ready[#ready+1]=key;queued[key]=true end
  local now=debugprofilestop and debugprofilestop() or GetTime()*1000
  if now-start>=self.db.settings.budget then break end
 end
 if not self.jobs.bags then self.bagsJobPending=nil end
 if not next(self.jobs) then self.jobQueue=nil;self.jobQueued=nil end
 if self.dirty and self.window and self.window:IsShown() and (not self.drawAt or GetTime()>=self.drawAt) then
  self.dirty=false; self.drawAt=GetTime()+0.2; self:Render()
 end
 if not self.scan and not self.trade and not next(self.jobs) and not self.mailDue and not self.browserRetry and not (self.listPriceDue and self.ah and self.view=='Lists') and not self:MarketWatchActive() and not (self.dirty and self.window and self.window:IsShown()) then self.driver:Hide() end
end
function A:Initialize()
 if self.initialized then return end
 self.initialized=true
 self:InitStorage()
 self.driver=CreateFrame('Frame'); self.driver:Hide()
 self.driver:SetScript('OnUpdate',function(_,dt) A:Tick(dt) end)
 self.events=CreateFrame('Frame')
 for _,event in ipairs({'AUCTION_HOUSE_SHOW','AUCTION_HOUSE_CLOSED','AUCTION_ITEM_LIST_UPDATE','AUCTION_OWNED_LIST_UPDATE','AUCTION_BIDDER_LIST_UPDATE','AUCTION_MULTISELL_START','AUCTION_MULTISELL_UPDATE','AUCTION_MULTISELL_FAILURE','NEW_AUCTION_UPDATE','CHAT_MSG_SYSTEM','UI_ERROR_MESSAGE','BAG_UPDATE','PLAYER_ENTERING_WORLD','BANKFRAME_OPENED','BANKFRAME_CLOSED','PLAYERBANKSLOTS_CHANGED','MAIL_SHOW','MAIL_CLOSED','MAIL_INBOX_UPDATE','PLAYER_LOGOUT','PLAYER_REGEN_ENABLED','MERCHANT_SHOW','MERCHANT_CLOSED','MERCHANT_UPDATE','TRAINER_SHOW','TRAINER_UPDATE','TRAINER_CLOSED','GOSSIP_SHOW','PLAYER_MONEY','SPELLS_CHANGED','CHAT_MSG_SKILL'}) do self.events:RegisterEvent(event) end
 self.events:SetScript('OnEvent',function(_,event,...) A:Event(event,...) end)
 SLASH_MORTOIZEAUCTIONS1='/mauc'; SLASH_MORTOIZEAUCTIONS2='/mauctions'
 SlashCmdList.MORTOIZEAUCTIONS=function(msg)
  if msg=='disenchant' or msg=='de' then A:OpenTool('disenchant','launcher');return end
  if msg=='recipes' or msg=='skillet recipe' then A:OpenTool('recipes','launcher'); return end
  if msg=='shopping' then A:ShowQueueSupplies();return end
  if msg=='skillet queue' then A:ImportSkillet('queue'); return end
  if msg=='vendorcheck' then A:VendorNavigationInfo(); return end
  if msg=='vendorstop' then A:StopProfessionNavigation(); return end
  if msg=='professions' then A:OpenTool('guide','launcher'); return end
  if msg=='config' then E:ToggleOptionsUI(); return end
  if msg=='clean' then A:Maintain(); return end
  if msg=='help' then A:ShowWindow('Help'); return end
  if msg=='status' then A:Notify(A:StorageSummary()); return end
  A:ShowWindow()
 end
 self:InstallHooks(); self:InstallAuctionHost(); self:Maintain(); self:SnapshotBags(false)
 self:InitUIPositions();self:InsertOptions(); self:InstallProfessionPresenters(); self:InstallSkilletBridge(); self:InstallProfessionIcons();self:UpdateDELaunchers()
end
function A:Event(event,...)
 local x,y=...
 if event=='PLAYER_ENTERING_WORLD' then self:InstallProfessionIcons();self:UpdateDELaunchers();return end
 if event=='MERCHANT_SHOW' or event=='MERCHANT_CLOSED' or event=='MERCHANT_UPDATE' or event=='AUCTION_HOUSE_CLOSED' or event=='BANKFRAME_CLOSED' then
  self:QueueSupplyEvent(event)
 end
 if event=='SPELLS_CHANGED' or event=='CHAT_MSG_SKILL' then self.liveGoalRecipes=nil;self:BrowseSkillsChanged();self:ProfessionProgressChanged(); return end
 if event=='PLAYER_MONEY' then self:Dirty();return end
 if event=='TRAINER_SHOW' or event=='TRAINER_UPDATE' or event=='TRAINER_CLOSED' then
  self.goalTrainerOpen=event~='TRAINER_CLOSED';self:ProfessionProgressChanged()
 end
 if event=='MERCHANT_SHOW' or event=='TRAINER_SHOW' or event=='GOSSIP_SHOW' then self:ProfessionNPCInteraction();return end
 if event=='AUCTION_HOUSE_SHOW' then
  self.auctionSession=(self.auctionSession or 0)+1;self:InvalidateOfferPage()
  self.ah=true; self.marketKey=self:MarketKey(); self:Trace('open',self.marketKey)
  GetOwnerAuctionItems(0); GetBidderAuctionItems(0)
  self:InstallAuctionHost(); self:ShowWindow('Buy');self:QueueSupplyEvent(event)
 elseif event=='AUCTION_HOUSE_CLOSED' then
  self:InvalidateOfferPage()
  self.ah=false;self:WorkspaceAHClosed(); if self.procurement then self:StopProcurement('closed') end; self:StopScan('closed'); if self.trade then self:FinishTrade('uncertain') end
  self:InvalidateBrowser();self.results={}; self.selected=nil; self.plan=nil; self.readyBuy=nil; self:ClearSellSelection(); self.listRefresh=nil; self:Dirty(); self:Maintain()
  if self.window then self.window:Hide() end
  if self.confirm then self.confirm.action=nil; self.confirm:Hide() end
 elseif event=='AUCTION_ITEM_LIST_UPDATE' then
  self:OfferListEvent()
  if self.scan and (self.scan.phase=='waiting' or self.scan.phase=='fast-read') then self.scan.eventAt=GetTime() end
 elseif event=='AUCTION_OWNED_LIST_UPDATE' or event=='AUCTION_BIDDER_LIST_UPDATE' then self:Dirty()
 elseif event=='BAG_UPDATE' then self.auctionableCache=nil; self:Job('bags',function() A:Yield(); A:SnapshotBags(false); if A.bankOpen then A:SnapshotBags(true) end; A:ProfessionProgressChanged(); if A.view=='Lists' and not A.procurement and not A.trade then A:QueueListPricing() end; A:Dirty() end)
 elseif event=='BANKFRAME_OPENED' then self.bankOpen=true; self:SnapshotBags(true); self:ProfessionProgressChanged();self:QueueSupplyEvent(event)
 elseif event=='BANKFRAME_CLOSED' then self.bankOpen=false
 elseif event=='PLAYERBANKSLOTS_CHANGED' then if self.bankOpen then self:SnapshotBags(true); self:ProfessionProgressChanged() end
 elseif event=='MAIL_SHOW' then self.mailOpen=true; self.inboxUpdated=nil; self.mailRetries=0; self.mailDue=GetTime()+0.3; self.driver:Show()
 elseif event=='MAIL_INBOX_UPDATE' then if self.mailOpen then self.inboxUpdated=true; self.mailDue=GetTime()+0.4; self.driver:Show() end
 elseif event=='MAIL_CLOSED' then self.mailOpen=false; self.mailDue=nil; self.mailSeen=nil
 elseif event=='PLAYER_LOGOUT' then self.db.session=nil
 elseif event=='PLAYER_REGEN_ENABLED' then
  if self.pendingDELaunchers then self:UpdateDELaunchers() end
  if self.wantWindow then self.wantWindow=nil; self:ShowWindow() end
  if self.pendingDisenchant then self.pendingDisenchant=nil;self:ShowDisenchant() end
 else self:TradingEvent(event,x,y) end
end
