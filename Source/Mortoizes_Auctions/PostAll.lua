local A=MortoizesAuctions
-- Original 3.3.5 permits queued StartAuction calls. Each native batch is uniform;
-- the remainder is a separate batch and ledger entry with proportional prices.
function A:PostRemainderPrice(price,size,fullSize)
 return price==0 and 0 or math.max(1,math.floor(price*size/fullSize))
end
function A:PostAllAmounts(stack,bid,buy,duration,available)
 local full=math.floor(available/stack);local tail=available%stack
 local deposit=CalculateAuctionDeposit(duration,stack)*full
 if tail>0 then deposit=deposit+CalculateAuctionDeposit(duration,tail) end
 return full,tail,deposit
end
function A:PostBagCount(key)
 local count=0
 for bag=0,4 do for slot=1,GetContainerNumSlots(bag) do
  if self:Key(GetContainerItemLink(bag,slot))==key then local _,n=GetContainerItemInfo(bag,slot);count=count+(n or 0) end
 end end
 return count
end
function A:PreparePostAll(stack,_,bid,buy,duration)
 local ok,why=self:CanTrade();if not ok then return self:Notify(why) end
 if self.scan or not self.sell then return end
 stack=self:Integer(stack,1,1000);duration=self:Integer(duration,1,3)
 bid=self:Integer(bid,1,2000000000);buy=self:Integer(buy,0,2000000000)
 if not stack or not duration or not bid or not buy or (buy>0 and buy<bid) then return self:Notify(self:L('Invalid prices or quantity.','Érvénytelen ár vagy mennyiség.')) end
 local available,maxStack=self:SellAvailability()
 if not available or available<1 or stack>maxStack then return self:Notify(self:L('No available items to post.','Nincs feladható tárgy.')) end
 local full,tail,deposit=self:PostAllAmounts(stack,bid,buy,duration,available)
 if GetMoney()<deposit then return self:Notify(self:L('Insufficient gold for the complete deposit.','Nincs elég arany a teljes letéthez.')) end
 local plan={key=self.sell.key,link=self.sell.link,batches={},index=1,total=available,completed=0,expected=self:PostBagCount(self.sell.key),duration=duration}
 while full>0 do
  local count=math.min(full,1000);full=full-count
  plan.batches[#plan.batches+1]={stack=stack,stacks=count,bid=bid,buyout=buy}
 end
 if tail>0 then plan.batches[#plan.batches+1]={stack=tail,stacks=1,bid=self:PostRemainderPrice(bid,tail,stack),buyout=self:PostRemainderPrice(buy,tail,stack)} end
 local t={kind='post',postAll=plan,phase='next',started=GetTime()};self.trade=t
 self:StartPostAllBatch(t,true)
end
function A:StartPostAllBatch(t,first)
 local plan=t.postAll;local r=plan.batches[plan.index]
 if not self.ah or InCombatLockdown() or self.scan or self.procurement or GetCursorInfo() then
  return self:FinishTrade(t.batchComplete and 'partial' or 'failed',self:L('Posting stopped: auction house, combat or cursor changed.','Feladás leállítva: az AH, a harci állapot vagy a kurzor megváltozott.'))
 end
 if not first then
  if t.loadCheckAt and GetTime()<t.loadCheckAt then return end;t.loadCheckAt=GetTime()+.1
  local found,waiting
  for bag=0,4 do for slot=1,GetContainerNumSlots(bag) do
   local link=GetContainerItemLink(bag,slot);local _,n,locked=GetContainerItemInfo(bag,slot)
   if n and n>0 and self:Key(link)==plan.key then
    if locked then waiting=true
    elseif not found and self:CanAuctionBagItem(bag,slot) then found={bag=bag,slot=slot,link=link,key=plan.key} end
   end
  end end
  if not found then
   if waiting then return end
   return self:FinishTrade('partial',self:L('Remaining item is unavailable.','A maradék tárgy nem elérhető.'))
  end
  self.loadingSell=true;ClearCursor();PickupContainerItem(found.bag,found.slot);ClickAuctionSellItemButton();ClearCursor();self.loadingSell=nil
  self.sell=found
 end
 local available,maxStack=self:SellAvailability()
 local deposit=CalculateAuctionDeposit(plan.duration,r.stack)*r.stacks
 if not available or r.stack>maxStack or available<r.stack*r.stacks or GetMoney()<deposit then
  return self:FinishTrade(t.batchComplete and 'partial' or 'failed',self:L('Sell slot, reserve, stock or gold changed.','Az eladási hely, a megtartás, a készlet vagy az arany megváltozott.'))
 end
 local entry,err=self:NewEntry('post',{key=plan.key,link=plan.link,count=r.stack*r.stacks,stack=r.stack,stacks=r.stacks,price=r.buyout,minBid=r.bid,deposit=deposit,duration=plan.duration,posted=0,postAll=true})
 if not entry then return self:FinishTrade(t.batchComplete and 'partial' or 'failed',err) end
 plan.group=plan.group or entry.id;entry.postGroup=plan.group
 t.entry=entry;t.batchComplete=nil;t.stacks=r.stacks;t.messages=0;t.acknowledged=0;t.phase='active';t.started=GetTime();t.stockCheckAt=nil;t.lastError=nil
 plan.expected=plan.expected-r.stack*r.stacks
 self.driver:Show();self:Submit('StartAuction',r.bid,r.buyout,plan.duration,r.stack,r.stacks)
end
function A:PostAllEvent(t,event,x,y)
 if event=='AUCTION_MULTISELL_FAILURE' then
  return self:FinishTrade((t.entry and (t.entry.posted or 0)>0 or t.batchComplete) and 'partial' or 'failed',t.lastError)
 end
 if t.phase~='active' then return end
 local posted
 if event=='CHAT_MSG_SYSTEM' and x==ERR_AUCTION_STARTED then t.messages=t.messages+1;posted=t.messages
 elseif event=='AUCTION_MULTISELL_UPDATE' and (not tonumber(y) or tonumber(y)==t.stacks) then posted=tonumber(x) end
 if posted then
  local prior=t.acknowledged
  t.acknowledged=math.min(t.stacks,math.max(t.acknowledged,posted))
  if t.acknowledged>prior then t.started=GetTime() end
  t.entry.posted=t.acknowledged;self:Dirty()
 end
end
function A:PostAllTick(t)
 if not t.entry then return end
 if GetTime()-t.started>20 then return self:FinishTrade(t.phase=='next' and 'partial' or 'uncertain',self:L('Posting timed out; no batch was resent.','A feladás várakozása lejárt; egyetlen részletet sem küldtünk újra.')) end
 if t.phase=='next' then return self:StartPostAllBatch(t) end
 if t.acknowledged<t.stacks or (t.stockCheckAt and GetTime()<t.stockCheckAt) then return end
 t.stockCheckAt=GetTime()+.1
 local count=self:PostBagCount(t.postAll.key)
 if count<t.postAll.expected then return self:FinishTrade('partial',self:L('Bag stock changed during posting.','Feladás közben megváltozott a táskakészlet.')) end
 if count~=t.postAll.expected then return end
 local plan=t.postAll;plan.completed=plan.completed+t.entry.count
 self:SetLedgerState(t.entry,'confirmed');t.entry.updated=self:Now();t.batchComplete=true;self:Changed()
 if plan.index==#plan.batches then return self:FinishTrade('confirmed') end
 plan.index=plan.index+1;t.phase='next';t.started=GetTime();self:Dirty()
end
function A:StopPosting()
 local t=self.trade
 if t and t.postAll then
  CancelSell()
  if self.trade==t then self:FinishTrade(t.batchComplete and 'partial' or 'uncertain',self:L('Posting stopped by player.','A játékos leállította a feladást.')) end
 else CancelSell() end
end
