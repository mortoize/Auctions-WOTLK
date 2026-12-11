local A=MortoizesAuctions
function A:Submit(name,...)
 self.writingTrade=true
 local ok,err=pcall(_G[name],...)
 self.writingTrade=nil
 if not ok then self:FinishTrade('uncertain',tostring(err)); self:Trace('api-error',err) end
end
function A:PurchaseError(reason)
 if self.procurement then self:StopProcurement(reason) else self:Notify(reason) end
end
function A:ArmBuy(live,bidOnly,procurement)
 local price=bidOnly and math.max(live.minBid,live.bid+(live.bid>0 and live.increment or 0)) or live.buyout
 if not price or price<=0 or live.high or live.owner=='' or live.owner==UnitName('player') or self.db.characters[GetRealmName()..'/'..live.owner] then return self:PurchaseError(self:L('This offer cannot be purchased.','Ez az ajánlat nem vásárolható meg.')) end
 if bidOnly and live.buyout>0 and price>=live.buyout then return self:PurchaseError(self:L('Next bid reaches buyout. Use Buyout.','A következő licit eléri a kivásárlást. Használd a Kivásárlást.')) end
 self.readyBuy={row=live,price=price,bidOnly=bidOnly,expires=GetTime()+20,procurement=procurement}
 self:Dirty();return true
end
-- The native page can change between the search, selection and hardware click.
function A:LiveBrowseOffer(row,index,bidOnly)
 local rows,counts=self:ReadOfferPage();local blocked
 for _,live in ipairs(rows) do
  if self:SamePurchase(live,row,bidOnly) then
   if self:OfferBlocked(live) then blocked=self.spentOffers[self:OfferIdentity(live)]
   elseif live.index==index then return live
   end
  end
 end
 for _,live in ipairs(rows) do if self:SamePurchase(live,row,bidOnly) and not self:OfferBlocked(live) then return live end end
 return nil,blocked
end

function A:SelectBrowseOffer(row)
 self.jobs.browseLocate=nil
 if self.scan and self.scan.query.browseLocate then
  self.scan.callback=nil
  self:StopScan('cancelled')
 end
 if not self:CanTrade() then return end
 self.readyBuy=nil
 local function locate()
  if A.selected~=row or A.view~='Buy' or not A:CanTrade() then return end
  if not A:LiveBrowseOffer(row,row.index) then
   A:PrepareBuy(row,row.buyout==0,false,nil,row)
  end
  A:Dirty()
 end
 if not self.scan and not self.jobs.commit then locate();return end
 self:Job('browseLocate',function()
  while A.scan or A.jobs.commit do
   if A.selected~=row or A.view~='Buy' or not A.ah then return end
   A:Yield()
  end
  locate()
 end)
end
function A:PrepareBuy(row,bidOnly,immediate,procurement,selection)
 if not row then return end
 local ok,why=self:CanTrade(procurement);if not ok then return self:PurchaseError(why) end
 if self.scan or self.jobs.commit then return end
 self.jobs.offerSettle=nil
 local wanted=self:Copy(row);self.readyBuy=nil
 local live,blocked=self:LiveBrowseOffer(row,row.index,bidOnly)
 if live then return self:ArmBuy(live,bidOnly,procurement) end
 -- A confirmed purchase can precede the native row removal. Give its list
 -- event a short chance to arrive before asking for the same page again.
 if blocked and GetTime()-blocked.at<.35 then
  self:Job('offerSettle',function()
   while GetTime()-blocked.at<.35 do
    if not A.ah or A.trade or (procurement and A.procurement~=procurement) or (selection and A.selected~=selection) then return end
    local current=A:LiveBrowseOffer(row,row.index,bidOnly)
    if current then A:ArmBuy(current,bidOnly,procurement);return end
    A:Yield()
   end
   A.jobs.offerSettle=nil;A:PrepareBuy(row,bidOnly,immediate,procurement,selection)
  end)
  return true
 end
 local query=self:OfferLocateQuery(wanted,bidOnly);query.browseLocate=selection~=nil
 local started=self:StartScan(query,function(s,reason)
  if selection and (A.selected~=selection or A.view~='Buy') then return end
  if procurement and A.procurement~=procurement then return end
  if reason~='found' then
   -- No bid has been submitted yet: an unverified offer can be skipped safely.
   if procurement and (reason=='complete' or reason=='timeout') then A:SkipProcurementOffer(procurement,reason=='timeout' and 'validation-timeout' or 'offer-missing');return end
   if selection and reason=='complete' and s.missing==0 then
    for i,r in ipairs(A.results or {}) do
     if r==selection then table.remove(A.results,i);break end
    end
    A:InvalidateBrowser(true)
   end
   A:Notify(A:L('Offer changed or disappeared. Select another offer.','Az ajánlat változott vagy eltűnt. Válassz másik ajánlatot.'));if A.procurement then A:StopProcurement(reason=='complete' and 'incomplete-quote' or reason) end;return
  end
  if A:ArmBuy(s.found,bidOnly,procurement) then A:Notify(A:L('Offer ready. Click Buy to purchase this stack.','Ajánlat előkészítve. Kattints a Megveszem gombra ehhez a stackhez.')) end
  -- PlaceAuctionBid must run in a real hardware event, never this scan callback.
 end,procurement)
 if not started and procurement then self:StopProcurement('query-rejected') end
end
function A:BuyClick(row,bidOnly,procurement)
 if not row then return end
 local ok,why=self:CanTrade(procurement);if not ok then return self:Notify(why) end
 if self.scan then return end
 -- Validate the current native row synchronously, retaining the click context.
 local ready=self.readyBuy
 if procurement and (not ready or ready.procurement~=procurement or self.jobs.procurement or not self:SamePurchase(ready.row,procurement.rows[procurement.index],bidOnly)) then return end
 local index=ready and ready.procurement==procurement and ready.bidOnly==bidOnly and self:SamePurchase(ready.row,row,bidOnly) and ready.row.index or row.index
 local live=self:LiveBrowseOffer(row,index,bidOnly)
 if live then
  if self:ArmBuy(live,bidOnly,procurement) then self:ExecuteBuy() end
 else
  self.jobs.browseLocate=nil
  local selection=not procurement and self.view=='Buy' and self.selected==row and row or nil
  self:PrepareBuy(row,bidOnly,false,procurement,selection)
 end
end
function A:ExecuteBuy()
 local ready=self.readyBuy; self.readyBuy=nil
 local ok,why=self:CanTrade(ready and ready.procurement); if not ok then return self:PurchaseError(why) end
 if not ready or GetTime()>ready.expires or self.scan then return self:PurchaseError(self:L('Offer validation expired.','Az ajánlat ellenőrzése lejárt.')) end
 local row=self:ReadRow('list',ready.row.index)
 if not self:SamePurchase(row,ready.row,ready.bidOnly) or self:OfferBlocked(row) or GetMoney()<ready.price then return self:PurchaseError(self:L('Offer or available gold changed.','Az ajánlat vagy az elérhető arany változott.')) end
 if ready.procurement and not self:ProcurementNeedsOffer(ready.procurement,row) then self:SkipProcurementOffer(ready.procurement,'quantity-met');return end
 local entry,err=self:NewEntry(ready.bidOnly and 'bid' or 'buy',{key=row.key,link=row.link,count=row.count,price=ready.price})
 if not entry then return self:PurchaseError(err) end
 local _,counts=self:ReadOfferPage()
 self.trade={kind='buy',entry=entry,started=GetTime(),row=row,offerSerial=self.offerSerial or 0,
  offerOccurrences=counts and counts[self:OfferIdentity(row)] or 1,acquisitionCallback=ready.procurement and ready.procurement.onPurchase}
 self:Trace('purchase-send',row.key..' x'..row.count..' index='..row.index..' queue='..(ready.procurement and ready.procurement.index or 0))
 self.driver:Show(); self:Submit('PlaceAuctionBid','list',row.index,ready.price)
end
function A:FinishTrade(state,reason)
 local t=self.trade; if not t then return end
 if not t.entry then
  self.trade=nil;self:Notify(reason or state);self:Dirty();return
 end
 if t.postAll and t.batchComplete then t.entry.sequenceState=state else self:SetLedgerState(t.entry,state) end
 t.entry.reason=reason; t.entry.updated=self:Now()
 self:Trace('trade',t.kind..':'..state..':'..(reason or ''))
 if t.kind=='buy' and t.entry.kind=='buy' and state=='confirmed' then
  self:MarkBoughtOffer(t)
  -- Remove one occurrence, never every identical stack. Keep the remaining
  -- snapshot, filter, sort and viewport; each subsequent purchase is revalidated.
  for i,r in ipairs(self.results or {}) do if self:SamePurchase(r,t.row,false) then table.remove(self.results,i); break end end
  if self.InvalidateBrowser then self:InvalidateBrowser() end
 end
 if t.kind=='buy' and self.plan then
  if state=='confirmed' and t.entry.kind=='buy' then
   for i,r in ipairs(self.plan.rows) do if self:SamePurchase(r,t.row,false) then table.remove(self.plan.rows,i); self.plan.cost=self.plan.cost-t.entry.price; self.plan.quantity=self.plan.quantity-t.entry.count; break end end
  else self.plan=nil end
 end
 self.trade=nil; self:SnapshotBags(false)
 if t.kind=='post' then
  self.auctionableCache=nil
  if state~='failed' or (self.sell and self:Have(self.sell.key,'bags')==0) then self:ClearSellSelection() end
 end
 self:Changed()
 if state=='confirmed' and t.acquisitionCallback then t.acquisitionCallback(t.entry) end
 if self.ProcurementTradeFinished then self:ProcurementTradeFinished(t,state) end
 if state~='confirmed' then self:Notify(self:L('Transaction: ','Művelet: ')..state..(reason and ' — '..reason or '')) end
 if self.ah then GetOwnerAuctionItems(0); GetBidderAuctionItems(0) end
end
function A:TradeTick()
 local t=self.trade
 if t and t.postAll then return self:PostAllTick(t) end
 if t and GetTime()-t.started>20 then self:FinishTrade('uncertain',self:L('No confirmation; not resent','Nincs visszaigazolás; nem küldtük újra')..(t.lastError and (' — '..t.lastError) or '')) end
end
function A:TradingEvent(event,x,y)
 local t=self.trade
 if event=='NEW_AUCTION_UPDATE' then self:Dirty() end
 if not t then return end
 if t.postAll and (event=='AUCTION_MULTISELL_UPDATE' or event=='AUCTION_MULTISELL_FAILURE' or (event=='CHAT_MSG_SYSTEM' and x==ERR_AUCTION_STARTED)) then return self:PostAllEvent(t,event,x,y) end
 if event=='UI_ERROR_MESSAGE' then
  local msg=type(x)=='string' and x or y
  if msg then t.lastError=msg;t.entry.lastError=msg;self:Trace('ui-error',msg) end
  -- Only native auction/bid rejection messages prove this purchase failed.
  -- Unrelated UI errors remain diagnostic and must never authorize a retry.
  if t.kind=='buy' then
   for _,key in ipairs({'ERR_ITEM_NOT_FOUND','ERR_NOT_ENOUGH_MONEY','ERR_AUCTION_BID_OWN','ERR_AUCTION_HIGHER_BID','ERR_AUCTION_BID_INCREMENT','ERR_AUCTION_MIN_BID','ERR_ITEM_MAX_COUNT','ERR_AUCTION_DATABASE_ERROR','ERR_AUCTION_HOUSE_DISABLED'}) do
    if type(_G[key])=='string' and msg==_G[key] then
     t.offerUnavailable=key=='ERR_ITEM_NOT_FOUND' or key=='ERR_AUCTION_HIGHER_BID' or key=='ERR_AUCTION_BID_INCREMENT' or key=='ERR_AUCTION_MIN_BID'
     self:FinishTrade('failed',msg);return
    end
   end
  end
 elseif event=='CHAT_MSG_SYSTEM' then
  if t.kind=='buy' and x==ERR_AUCTION_BID_PLACED then self:FinishTrade('confirmed')
  elseif t.kind=='cancel' and x==ERR_AUCTION_REMOVED then self:FinishTrade('confirmed')
  elseif t.kind=='post' and x==ERR_AUCTION_STARTED then
   t.messages=(t.messages or 0)+1; t.entry.posted=math.max(t.entry.posted or 0,t.messages)
   if t.entry.posted>=t.stacks then self:FinishTrade('confirmed') else t.started=GetTime(); self:Dirty() end
  end
 elseif event=='AUCTION_MULTISELL_UPDATE' and t.kind=='post' then
  t.entry.posted=math.max(t.entry.posted or 0,tonumber(x) or 0); t.started=GetTime()
  if t.entry.posted>=t.stacks then self:FinishTrade('confirmed') end
 elseif event=='AUCTION_MULTISELL_FAILURE' and t.kind=='post' then self:FinishTrade((t.entry.posted or 0)>0 and 'partial' or 'failed',t.lastError)
 end
end
function A:LoadSell(bag,slot,expectedKey)
 local ok,why=self:CanTrade(); if not ok then return self:Notify(why) end
 if self.scan then return self:Notify(self:L('Stop the search before loading an item.','Tárgybetöltés előtt állítsd le a keresést.')) end
 if GetCursorInfo() then return self:Notify(self:L('Clear the cursor first.','Előbb ürítsd a kurzort.')) end
 local link=GetContainerItemLink(bag,slot); local _,count,locked=GetContainerItemInfo(bag,slot)
 local key=self:Key(link)
 if not key or not count or count<=0 or (expectedKey and key~=expectedKey) then self:ClearSellSelection(); return end
 if locked then return end
 ClearCursor(); PickupContainerItem(bag,slot); self.loadingSell=true; ClickAuctionSellItemButton(); self.loadingSell=nil; ClearCursor()
 local name=GetAuctionSellItemInfo(); if not name or name~=GetItemInfo(link) then self:ClearSellSelection(); return self:Notify(self:L('Item cannot be auctioned.','A tárgy nem aukcionálható.')) end
 self.sell={link=link,key=key,bag=bag,slot=slot}; self.sellDirty=false; self:Dirty()
 return true
end
function A:SellSlotLimits()
 local sell=self.sell
 if not sell or self:Key(GetContainerItemLink(sell.bag,sell.slot))~=sell.key then return end
 local name,_,_,_,_,_,_,maxStack,total=GetAuctionSellItemInfo()
 if name and name==GetItemInfo(sell.link) and maxStack and maxStack>0 and total then
  return total,maxStack
 end
end
function A:SellAvailability()
 local total,maxStack=self:SellSlotLimits()
 if not total then return end
 self:SnapshotBags(false)
 return math.max(0,math.min(total,self:Have(self.sell.key,'bags')-self:Rule(self.sell.key).keep)),maxStack
end
function A:PreparePost(stack,stacks,bid,buyout,duration)
 local ok,why=self:CanTrade(); if not ok then return self:Notify(why) end
 if self.scan or not self.sell then return self:Notify(self:L('Load an item and stop scanning first.','Előbb tölts be tárgyat és állítsd le a scant.')) end
 stack=self:Integer(stack,1,1000); stacks=self:Integer(stacks,1,1000); duration=self:Integer(duration,1,3)
 bid=self:Integer(bid,1,2000000000); buyout=self:Integer(buyout,0,2000000000)
 if not stack or not stacks or not duration or not bid or not buyout or (buyout>0 and buyout<bid) then return self:Notify(self:L('Invalid prices or quantity.','Érvénytelen ár vagy mennyiség.')) end
 local available,maxStack=self:SellAvailability()
 if not available or stack>maxStack or stack*stacks>available then return self:Notify(self:L('Not enough available items, or stack too large.','Nincs elég elérhető tárgy, vagy túl nagy a stack.')) end
 local deposit=CalculateAuctionDeposit(duration,stack)*stacks
 if not deposit or GetMoney()<deposit then return self:Notify(self:L('Insufficient gold for deposit.','Nincs elég arany a letéthez.')) end
 local request={sell=self:Copy(self.sell),stack=stack,stacks=stacks,bid=bid,buyout=buyout,duration=duration,deposit=deposit}
 self:ExecutePost(request)
end
function A:ExecutePost(r)
 local ok,why=self:CanTrade(); if not ok then return self:Notify(why) end
 if self.scan or not self.sell or not r.sell or self.sell.key~=r.sell.key then return end
 local available,maxStack=self:SellAvailability()
 if not available or r.stack*r.stacks>available or r.stack>maxStack or GetMoney()<CalculateAuctionDeposit(r.duration,r.stack)*r.stacks then return self:Notify(self:L('Sell slot, stock or gold changed.','Az eladási hely, készlet vagy arany változott.')) end
 local entry,err=self:NewEntry('post',{key=r.sell.key,link=r.sell.link,count=r.stack*r.stacks,stack=r.stack,stacks=r.stacks,price=r.buyout,minBid=r.bid,deposit=r.deposit,duration=r.duration,posted=0})
 if not entry then return self:Notify(err) end
 self.trade={kind='post',entry=entry,stacks=r.stacks,started=GetTime()}; self.driver:Show()
 self:Submit('StartAuction',r.bid,r.buyout,r.duration,r.stack,r.stacks)
end
function A:PrepareCancel(row)
 if not row then return end
 local captured=self:Copy(row)
  local ok,why=A:CanTrade(); if not ok then return A:Notify(why) end
  local live=A:ReadRow('owner',captured.index)
  if A.scan or not A:SameOffer(live,captured) or live.saleStatus~=0 or (CanCancelAuction and not CanCancelAuction(captured.index)) then return A:Notify(A:L('Auction changed or search active. Refresh.','Az aukció változott, vagy keresés fut. Frissíts.')) end
  local e,err=A:NewEntry('cancel',{key=live.key,link=live.link,count=live.count,price=live.bid})
  if not e then return A:Notify(err) end
  A.trade={kind='cancel',entry=e,started=GetTime()}; A.driver:Show(); A:Submit('CancelAuction',live.index)
end
