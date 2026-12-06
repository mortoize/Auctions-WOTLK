local A=MortoizesAuctions
local spells={[171]=2259,[164]=2018,[333]=7411,[202]=4036,[182]=2366,[773]=45357,[755]=25229,[165]=2108,[186]=2575,[393]=8613,[197]=3908,[185]=2550,[129]=3273,[356]=7620}
function A:ProfessionRoute(id)
 for _,r in ipairs(self.professionData.routes) do if r.id==tostring(id) then return r end end
end
function A:ProfessionSkill(route)
 local localized=GetSpellInfo and GetSpellInfo(spells[route.skillLineId] or 0)
 for i=1,(GetNumSkillLines and GetNumSkillLines() or 0) do
  local name,header,_,rank=GetSkillLineInfo(i)
  if not header and (name==localized or name==route.baseProfession or name==route.name) then return math.max(1,math.min(450,rank or 1)),true end
 end
 return 1,false
end
function A:ProfessionMaterials(id,start,mode)
 local r=self:ProfessionRoute(id); start=self:Integer(start,1,450)
 if not r or not start then return nil,'invalid-profession-start' end
 local packed=self.professionData.packed[r.starts[start]]; local result={}
 for item,expected,stocked in packed:gmatch('(%d+):(%d+):(%d+)') do
  local info=self.professionData.items[item]; local quantity=tonumber(mode=='expected' and expected or stocked)
  if quantity>0 then result[#result+1]={key=item,itemId=tonumber(item),name=info.name,quantity=quantity,expected=tonumber(expected),stocked=tonumber(stocked),source=info.source,sourceDetail=info.sourceDetail,scope='bags',cap=0} end
 end
 table.sort(result,function(a,b) return a.name<b.name end); return result
end
function A:RouteRecipeKnown(spell, route, learned)
 if not spell then return false end
 if IsSpellKnown and IsSpellKnown(spell.id) then return true end
 if not learned then return false end
 local recipes=self:OwnRecipes()
 if recipes[spell.id] then return true end
 -- Skillet can store an output link without the numeric recipe spell.
 local profession=route.baseProfession or route.name
 local name=(GetSpellInfo and GetSpellInfo(spell.id)) or spell.name
 for output in pairs(spell.out or {}) do
  if recipes['skillet:'..profession..':'..name..':'..output] then return true end
 end
 return false
end

function A:ProfessionShoppingRows(route, skill, mode, learned, choices)
 local limit,target,known=self:ProfessionGoalLimit(route,learned)
 if (target and target.invalid) or known or (skill>=limit and not target) then return {},{} end
 local remaining=false
 for _,i in ipairs(choices or {}) do
  local alt=route.alternativeRecipes[i]
  if alt and alt.start<limit and alt['end']>skill then remaining=true;break end
 end
 local steps=self:GoalRouteSteps(route,choices,limit)
 local used={}
 local rows=self:RouteMaterials(route,steps,skill,mode,used,not remaining,limit)
 if target then used[target.id]=target end
 for _,id in ipairs(self:Keys(used)) do
  local spell=used[id]
  local auctionBook=self.routeBooks[id]
  local book=auctionBook or self.vendorOnlyBooks[id]
  local source=auctionBook and 'ah_recipe' or 'vendor_recipe'
  if target and target.id==id and target.books then
   local selected=self:GoalTeachingItem(target)
   book=selected
   source=selected and selected[3] and 'ah_recipe' or 'bound_book'
  elseif not book and target and target.id==id and target.bookID then
   book={target.bookID,target.bookName}
   source=target.auctionBook and 'ah_recipe' or 'bound_book'
  end
  if book then
   rows[#rows+1]={key=tostring(book[1]),itemId=book[1],name=book[2],quantity=1,
    source=source,bookSkill=spell.requires or 0,scope='bank',cap=0,bookSpell=id,recipeKnown=(not target or target.id~=id) and self:RouteRecipeKnown(spell,route,learned)}
  end
 end
 -- Price and prepare the route's recipe books before its bulk reagents.
 table.sort(rows,function(a,b)
  if a.bookSkill~=b.bookSkill then return (a.bookSkill or math.huge)<(b.bookSkill or math.huge) end
  return a.name<b.name
 end)
 return rows,used
end

function A:AcquisitionMissing(entry,purchased)
 local have=self:Have(entry.key,entry.scope or 'bags')
 local pending=entry.queueDemand and self:QueueIncoming(entry.key) or entry.fromRecipeList and self:ListIncoming(entry.key) or 0
 return math.max(0,entry.quantity-have-pending-(purchased or 0))
end
function A:IsAuctionMaterial(entry)
 if entry.auctionAllowed~=nil then return entry.auctionAllowed end
 return entry.source==nil or entry.source=='ah' or entry.source:sub(1,3)=='ah_'
end
-- This queue buys only an explicitly started, fully quoted plan. Every stack
-- is re-queried and checked before spending; ambiguous receipts stop the queue.
function A:QuoteMaterials(entries,extra,callback,onProgress,continueUnavailable,reuse,listPrices,professionScan)
 if self.scan or self.trade or self.procurement or self.jobs.commit then return nil,'busy' end
 local job={entries=self:Copy(entries),index=0,plans={},prices={},unavailable={},unverified={},professionScan=professionScan,cost=0,extra=self:Integer(extra or 0,0,200) or 0,callback=callback}
 self.procurement=job
 local function nextItem()
  if A.procurement~=job then return end
  job.index=job.index+1; local e=job.entries[job.index]
  if not e then
   A.procurement=nil; job.at=A:Now(); job.complete=next(job.unavailable)==nil and not next(job.unverified)
   A.operationResult={text=#job.plans>0 and A:L('Prices ready — available materials can be purchased.','Árak készen — az elérhető anyagok megvásárolhatók.') or (job.complete and A:L('All required materials are available in stock or pending mail.','Minden szükséges anyag megvan készleten vagy postán.') or A:L('No suitable offers. Refresh prices to search again.','Nincs megfelelő ajánlat. Új kereséshez frissítsd az árakat.')),state=job.complete and 'complete' or 'partial'}
   if next(job.unverified) then
    A.operationResult={text=A:L('Some prices could not be verified. Refresh to retry.','Néhány árat nem sikerült ellenőrizni. Próbáld újra az árkeresést.'),state='partial'}
   end
   callback(job); A:Dirty(); return
  end
  local missing=A:AcquisitionMissing(e)
  if not A:IsAuctionMaterial(e) or (missing==0 and not listPrices) then nextItem(); return end
  if missing==0 and listPrices=='auto' then
   local market=A:Market(false)
   local item=market and market.items[e.key]
   local age=item and item.coverage=='complete' and item.lastChecked and A:Now()-item.lastChecked
   if age and age>=0 and age<(A.db.settings.professionRefreshMinutes or 10)*60 then
    job.prices[e.key]={unit=item.available and item.completeMinimum or nil}
    if onProgress then onProgress(nil,job) end
    nextItem();return
   end
  end
  local extra=e.source=='ah_recipe' and 0 or job.extra
  local cached=reuse and A:GetProfessionScanCache(e,missing,extra)
  if cached then
   if cached.plan then
    local plan=A:Copy(cached.plan); plan.entry=e; job.plans[#job.plans+1]=plan; job.cost=job.cost+plan.cost
    if onProgress then onProgress(plan,job) end
   else job.unavailable[e.key]=cached.reason; if onProgress then onProgress(nil,job) end end
   A:Dirty(); nextItem(); return
  end
  local function unverified(reason,stop)
   job.unverified[e.key]=reason
   if stop then
    for i=job.index+1,#job.entries do job.unverified[job.entries[i].key]=reason end
    job.index=#job.entries
   end
   if onProgress then onProgress(nil,job) end
   nextItem()
  end
  local name=GetItemInfo('item:'..e.key) or e.name
  if not name then A:StopProcurement('item-cache'); return end
  local started=A:StartScan({name=name,key=e.key,link=A:ItemLink(e.key),private=true,summaryOnly=listPrices and missing==0},function(s,reason)
   if A.procurement~=job then return end
   if job.professionScan then
    if reason=='timeout' then unverified(reason,true);return end
    if reason=='complete' and (s.missing>0 or s.rowsTruncated) then unverified('incomplete-quote');return end
   end
   if reason~='complete' or s.missing>0 or s.rowsTruncated then A:StopProcurement('incomplete-quote'); return end
   if listPrices then
    local stats=s.stats[e.key]
    job.prices[e.key]={unit=stats and stats.minimum,complete=true}
    if onProgress then onProgress(nil,job) end
    if missing==0 then A:Dirty();nextItem();return end
   end
   local ok,err=A:PlanPurchase(s.rows,e.key,missing,extra,e.cap,0,function(plan,why,code)
    if A.procurement~=job then return end
    if not plan then
     if job.professionScan and code=='planning-limit' then
      A.jobs.planner=nil;unverified(code);return
     end
     if continueUnavailable and code=='unavailable' then
      job.unavailable[e.key]=why
      if reuse then A:PutProfessionScanCache(e,missing,extra,nil,why) end
      if onProgress then onProgress(nil,job) end; A:Dirty()
      A.jobs.planner=nil; nextItem(); return
     end
     A:StopProcurement(why or code or 'unavailable'); return
    end
    plan.entry=e; plan.need=missing; if reuse then A:PutProfessionScanCache(e,missing,extra,plan) end; job.plans[#job.plans+1]=plan; job.cost=job.cost+plan.cost
    if onProgress then onProgress(plan,job) end; A:Dirty()
    A.jobs.planner=nil; nextItem()
   end)
   if not ok then
    if job.professionScan and err=='quantity-limit' then unverified(err) else A:StopProcurement(err) end
   end
  end,job)
  if not started then A:StopProcurement('query-rejected') end
 end
 nextItem(); return true
end
function A:StopProcurement(reason)
 local p=self.procurement; self.procurement=nil
 if self.readyBuy and self.readyBuy.procurement==p then self.readyBuy=nil end
 if p and self.scan and (self.scan.query.private or self.scan.query.find) then self:StopScan('cancelled') end
 self.jobs.procurement=nil
 if not p then return end
 self.jobs.planner=nil
 if p and p.callback then p.callback(nil,reason or 'cancelled') end
 self:Notify(self:L('Acquisition stopped: ','Beszerzés leállt: ')..self:TextToken(reason or 'cancelled'))
end
function A:BuyMaterialQuote(quote,budget,onPurchase)
 local ok,why=self:CanTrade(); if not ok then return nil,why end
 if self.scan or self.procurement or self.jobs.commit then return nil,'busy' end
 if not quote or self:Now()-(quote.at or 0)>120 then return nil,'quote-expired' end
 budget=self:Integer(budget,1,2000000000)
 if not budget or quote.cost>math.min(budget,GetMoney()) then return nil,'budget' end
 local q={rows={},index=0,spent=0,budget=budget,onPurchase=onPurchase,buying=true,quote=quote,limits={},extra=quote.extra or 0,skipped=self:Count(quote.unavailable)}
 if quote.professionPlan and self.panels then q.panel=self.panels.Professions
  if quote.goalRevision and quote.goalRevision~=(q.panel.goalRevision or 0) then return nil,'stock-changed' end
 end
 for _,p in ipairs(quote.plans) do
  -- Inventory changes invalidate the accepted quantities rather than overbuying.
  if self:AcquisitionMissing(p.entry)~=p.need then return nil,'stock-changed' end
  local total=0;for _,row in ipairs(p.rows) do if row.key~=p.entry.key then return nil,'invalid-plan' end;total=total+row.count end
  if total>p.need+q.extra or q.limits[p.entry.key] then return nil,'invalid-plan' end
  q.limits[p.entry.key]={queueDemand=p.entry.queueDemand,target=p.entry.quantity,scope=p.entry.scope or 'bags',base=self:Have(p.entry.key,p.entry.scope or 'bags')+(p.entry.queueDemand and self:QueueIncoming(p.entry.key) or p.entry.fromRecipeList and self:ListIncoming(p.entry.key) or 0),bought=0,maximum=total}
  for _,row in ipairs(p.rows) do q.rows[#q.rows+1]=self:Copy(row) end
 end
 if #q.rows==0 then return nil,'empty' end
 self.procurement=q; self:ProcurementNext(); return true
end
function A:ProcurementNeedsOffer(q,row)
 local limit=q.limits and q.limits[row.key]
 if not limit then return true end
 if limit.queueDemand and q.listName then
  local list=self.db.lists[q.listName]
  if not list or not self:RefreshQueueShoppingList(list) then return false end
  local needed=0
  for _,entry in ipairs(list) do if entry.key==row.key then needed=self:AcquisitionMissing(entry);break end end
  if needed==0 or row.count>needed+(q.extra or 0) then return false end
 end
 if q.quote and q.quote.professionPlan and self.panels and q.panel==self.panels.Professions then
  if q.quote.goalRevision and q.quote.goalRevision~=(q.panel.goalRevision or 0) then return false end
  local route=q.panel.route and self:ProfessionRoute(q.panel.route.value)
  if route then
   local rank,learned=self:ProfessionSkill(route)
   local cap,recipe,known=self:ProfessionGoalLimit(route,learned)
   if learned and q.panel.detectedSkill~=rank and not self.jobs.professionProgress then self:RefreshProfessionProgress() end
   local entry=q.panel.byKey and q.panel.byKey[row.key]
   if known or (learned and rank>=cap and not (recipe and entry and entry.bookSpell==recipe.id)) then return false end
  end
  if self.jobs.bags then
   self:SnapshotBags(false)
   if self.bankOpen then self:SnapshotBags(true) end
  end
  if self.jobs.bags or self.jobs.professionProgress then self:RefreshProfessionProgress() end
  local current=q.panel.byKey and q.panel.byKey[row.key]
  if not current or self:ProfessionNeed(current)==0 then return false end
  if row.count>self:ProfessionNeed(current)+(current.source=='ah_recipe' and 0 or q.extra or 0) then return false end
 end
 local need=math.max(0,limit.target-math.max(limit.base+limit.bought,self:Have(row.key,limit.scope)))
 return need>0 and row.count<=need+(q.extra or 0) and limit.bought+row.count<=limit.maximum
end
function A:ProcurementNext()
 local q=self.procurement; if not q or not q.buying then return end
 q.index=q.index+1; local row=q.rows[q.index]
 if not row then
  self.procurement=nil;self.readyBuy=nil
  self.operationResult={text=self:L('Purchase queue finished.','A vásárlási sor befejeződött.'),state='complete'}
  if (q.skipped or 0)>0 then self:Notify(self:L('Acquisition finished; skipped offers: ','Beszerzés befejezve; kihagyott ajánlatok: ')..q.skipped..self:L('. Missing quantities remain on the list.','. A hiányzó mennyiségek a listán maradnak.'))
  elseif q.quote and next(q.quote.unverified or {}) then
   local msg=self:L('Verified offers purchased. Refresh the remaining prices.','Az ellenőrzött ajánlatokat megvetted. Frissítsd a hátralévő árakat.')
   self.operationResult={text=msg,state='partial'};self:Notify(msg)
  else self:Notify(self:L('Acquisition complete; purchased items arrive by mail.','Beszerzés kész; a megvett tárgyak postán érkeznek.')) end
  local p=q.panel
  if (q.skipped or 0)>0 and self.ah and p then
   self.operationResult={text=self:L('Offers disappeared — refreshing remaining materials.','Eltűnt ajánlatok — a hiányzó anyagok árfrissítése.'),state='working'}
   if self.panels and p==self.panels.Lists and p.name:GetText()==q.listName then self:StartListPriceScan()
   elseif self.panels and p==self.panels.Professions then self:StartProfessionPriceScan(true,nil,nil,nil,q.quote.booksOnly) end
  end
  self:Dirty();return
 end
 if q.spent+row.buyout>q.budget then self:StopProcurement('budget'); return end
 if not self:ProcurementNeedsOffer(q,row) then self:SkipProcurementOffer(q,'quantity-met');return end
 self:PrepareBuy(row,false,true,q)
end
function A:ScheduleProcurementNext(q)
 self:Job('procurement',function()
  A:Yield()
  while A.jobs.commit do A:Yield() end
  if A.procurement==q then A:ProcurementNext() end
 end)
end
function A:SkipProcurementOffer(q,reason)
 if self.procurement~=q or not q.buying then return end
 if reason~='quantity-met' then q.skipped=(q.skipped or 0)+1 end
 local row=q.rows[q.index]
 self.readyBuy=nil
 self:Trace('purchase-skip',(row and row.key or '?')..':'..tostring(reason))
 self:Notify(reason=='quantity-met' and self:L('Stack no longer needed or exceeds remaining quantity; continuing.','A stack már nem szükséges vagy meghaladja a hiányzó mennyiséget; folytatás.') or self:L('Offer unavailable; continuing with the next one.','Az ajánlat nem elérhető; folytatás a következővel.'))
 self:ScheduleProcurementNext(q)
end
function A:ProcurementTradeFinished(trade,state)
 local q=self.procurement; if not q or not q.buying then return end
 if trade.entry.kind=='buy' and state=='failed' and trade.offerUnavailable then self:SkipProcurementOffer(q,trade.entry.reason);return end
 if trade.entry.kind~='buy' or state~='confirmed' then self:StopProcurement(trade.entry.reason or state); return end
 if q.quote and q.quote.goalRevision and q.panel and q.quote.goalRevision~=(q.panel.goalRevision or 0) then
  self:StopProcurement('cancelled');return
 end
 q.spent=q.spent+trade.entry.price
 local limit=q.limits and q.limits[trade.entry.key];if limit then limit.bought=limit.bought+trade.entry.count end

 self:ScheduleProcurementNext(q)
end

function A:ProfessionAuctionMaterial(entry)
 local source=entry.source or ''
 if source=='vendor' then return self.db.settings.professionVendor==true end
 if source=='farm' or source=='gather' or source:find('farm',1,true) then return self.db.settings.professionFarm~=false end
 return self:IsAuctionMaterial(entry)
end
function A:ProfessionItemLink(row)
 return self:ItemLink(row.key) or ('|cffffffff|Hitem:'..row.key..':0:0:0:0:0:0:0:80|h['..row.name..']|h|r')
end

-- Display estimates only. Never construct an executable purchase plan from history.
function A:ProfessionCachedUnit(key)
 local market=self:Market(false); local item=market and market.items[key]
 if not item then return end
 if item.minimum and item.minimum>0 and item.lastSeen and self:Now()-item.lastSeen<=self.db.settings.days*86400 then
  return item.minimum,item.lastSeen
 end
 local reference=self:Reference(key)
 if reference and reference>0 then
  local latest
  for _,day in ipairs(item.days or {}) do if day[2] and (not latest or day[1]*86400>latest) then latest=day[1]*86400 end end
  return reference,latest
 end
end
function A:ProfessionDisplayPrices()
 local p=self.panels.Professions; local quote=p.quote or p.quoteProgress or {}
 local live={}; for _,plan in ipairs(quote.plans or {}) do live[plan.entry.key]=plan.cost end
 local out={rows={},total=0,cached=0,unpriced=0,excluded=0,needed=0}
 for _,row in ipairs(p.materials or {}) do
  local need=self:ProfessionNeed(row); local price={}
  if need==0 then price.cost=0; price.kind='owned'
  elseif not self:ProfessionAuctionMaterial(row) then price.kind='excluded'; out.excluded=out.excluded+1
  else
   out.needed=out.needed+1
   if live[row.key] then price.cost=live[row.key]; price.kind='live'
   elseif quote.unverified and quote.unverified[row.key] then price.kind='unverified'
   elseif quote.unavailable and quote.unavailable[row.key] then price.kind='unavailable'
   else
    local unit,at=self:ProfessionCachedUnit(row.key)
    if unit then price.cost=math.ceil(unit*need); price.kind='cache'; price.at=at; price.unit=unit; out.cached=out.cached+1 end
   end
   if not price.cost then out.unpriced=out.unpriced+1 end
  end
  out.total=out.total+(price.cost or 0); out.rows[row.key]=price; row.professionPrice=price
 end
 return out
end

function A:ProfessionScanKey(entry,need,extra)
 return table.concat({self.marketKey or self:MarketKey(),entry.key,need,extra,entry.cap or 0,entry.scope or 'bags'},'|')
end
function A:GetProfessionScanCache(entry,need,extra)
 local minutes=self.db.settings.professionRefreshMinutes or 10
 if minutes<=0 then return end
 local record=self.professionScanCache and self.professionScanCache[self:ProfessionScanKey(entry,need,extra)]
 if record and self:Now()-record.at>=0 and self:Now()-record.at<minutes*60 then return record end
end
function A:PutProfessionScanCache(entry,need,extra,plan,reason)
 self.professionScanCache=self.professionScanCache or {}
 local cache=self.professionScanCache; local key=self:ProfessionScanKey(entry,need,extra)
 cache[key]=nil
 local rows=plan and #plan.rows or 0; if rows>2000 then return end
 local count,total=0,rows
 for _,r in pairs(cache) do count=count+1; total=total+(r.plan and #r.plan.rows or 0) end
 while count>=128 or total>2000 do
  local oldest,at; for k,r in pairs(cache) do if not at or r.at<at then oldest=k; at=r.at end end
  if not oldest then break end
  total=total-(cache[oldest].plan and #cache[oldest].plan.rows or 0); cache[oldest]=nil; count=count-1
 end
 cache[key]={at=self:Now(),plan=plan and self:Copy(plan),reason=reason}
end
function A:ProfessionSpellName(route)
 return GetSpellInfo and GetSpellInfo(route.skillLineId==186 and 2656 or spells[route.skillLineId] or 0)
end
