local A=MortoizesAuctions
function A:StartFullScan()
 self:StartScan(self.db.settings.scanMode=='getall' and {fast=true} or {name='',full=true})
end
function A:ReadRow(list,i)
 local link=GetAuctionItemLink(list,i); local key=self:Key(link)
 local name,texture,count,quality,usable,level,minBid,increment,buyout,bid,high,owner,status=GetAuctionItemInfo(list,i)
 if list=='owner' or list=='bidder' then bid=bid or 0 end
 if not key or not name or not count or count<=0 or not minBid or not bid then return nil end
 return {key=key,link=link,name=name,texture=texture,count=count,quality=quality or 0,usable=usable,level=level or 0,minBid=minBid,increment=increment or 0,buyout=buyout or 0,bid=bid,high=high,owner=owner or '',saleStatus=status or 0,index=i,timeLeft=GetAuctionItemTimeLeft(list,i),at=self:Now()}
end
function A:SameOffer(a,b)
 return a and b and a.key==b.key and a.count==b.count and a.buyout==b.buyout and a.minBid==b.minBid and a.bid==b.bid and a.owner==b.owner
end
function A:StartScan(query,callback,procurement)
 local ok,why=self:CanTrade(procurement); if not ok then return self:Notify(why) end
 if self.scan and self.scan.query.browseLocate and not (query and query.browseLocate) then
  self.scan.callback=nil;self:StopScan('cancelled')
 end
 if self.scan then return self:Notify(self:L('A search is already active. Pause or stop it first.','Már fut keresés. Előbb szüneteltesd vagy állítsd le.')) end
 query=self:Copy(query or {})
 if query.marketWatch then query.full=true;query.fast=nil end
 if query.fast then
  local _,all=CanSendAuctionQuery()
  if not all then return self:Notify(self:L('Fast scan is unavailable (server cooldown or disabled). Use paged scan or retry later.','Gyors scan most nem elérhető (szerveres várakozás vagy tiltás). Válaszd a lapozott scant, vagy próbáld később.')) end
  query={name='',full=true,fast=true}
 end
 query.name=tostring(query.name or '')
 for field,max in pairs({minLevel=80,maxLevel=80,class=32,subclass=64,invType=64,quality=6}) do
  if query[field]~=nil then local v=self:Integer(query[field],field=='quality' and 0 or 1,max); if not v then return self:Notify(self:L('Invalid search filter: ','Érvénytelen keresési szűrő: ')..field) end; query[field]=v end
 end
 if query.minLevel and query.maxLevel and query.minLevel>query.maxLevel then return self:Notify(self:L('Minimum level exceeds maximum.','A minimumszint nagyobb a maximumnál.')) end
 if query.class and GetAuctionItemClasses and query.class>select('#',GetAuctionItemClasses()) then return self:Notify(self:L('Unknown auction category.','Ismeretlen aukciós kategória.')) end
 if #query.name>63 then return self:Notify(self:L('Search text exceeds 63 bytes. Use a shorter name.','A keresés 63 bájtnál hosszabb. Használj rövidebb nevet.')) end
 if self.jobs.commit then return self:Notify(self:L('Finishing price summaries; retry shortly.','Árösszesítés folyamatban; próbáld újra egy pillanat múlva.')) end
 if not query.private and not query.find and not query.full and self.InvalidateBrowser then
  self:InvalidateBrowser()
  if self.panels and self.panels.Buy and not self.browseQueryOwn then self:LoadBrowseForm({query=query}); self.panels.Buy.applied={} end
 end
 self.jobs.sort=nil; self.jobs.planner=nil; self.readyBuy=nil
 if not query.find then self.plan=nil end
 if not query.browseLocate then self.selected=nil end
 self.scan={query=query,phase='query',page=query.find and query.preferredPage or 0,rows={},stats={},itemCount=0,market=self.marketKey or self:MarketKey(),started=self:Now(),callback=callback,retries=0,pages=0,missing=0}
 self.scanProgress=nil; self.commitProgress=nil;self.operationResult=nil
 self.status=self:L('Searching…','Keresés…'); self.driver:Show(); self:Dirty(); return true
end
function A:StopScan(reason)
 local s=self.scan; if not s then return end
 self.scan=nil
 if reason=='paused' then self.paused=self:Copy(s.query); self.paused.fast=nil else self.paused=nil end
 if not s.query.private and not s.query.find and not s.query.full then self.results=s.rows; self.resultQuery=s.query; self.resultComplete=reason=='complete' and s.missing==0 and not s.rowsTruncated; self.resultTruncated=s.rowsTruncated; self.resultRead=s.processed; self.resultAt=self:Now() end
 self:Trace('scan-end',reason..' pages='..s.pages..' missing='..s.missing)
 self.scanProgress={processed=s.processed or s.pages*50,total=s.total,complete=false,reason=reason,phase='stopped'}
 local complete=reason=='complete' and s.missing==0
 local eligible=not s.query.marketWatch and not s.query.find and not s.query.usable and not s.query.minLevel
  and not s.query.maxLevel and not s.query.quality and not s.query.class and not s.query.subclass and not s.query.invType
 if not s.query.find then self:Job('commit',function()
  local rejected=0; local done=0; local total=A:Count(s.stats)
  A.commitProgress={done=0,total=total}; A:Dirty()
  for key,st in pairs(s.stats) do
   A:StatsFinish(st)
   local ok,err=A:RecordSnapshot(key,st.link,st,complete and eligible and (s.query.full or s.query.key or st.exactName) and 'complete' or 'partial',s.market)
   if not ok then rejected=rejected+1; A:Trace('storage-limit',err) end
   done=done+1; A.commitProgress.done=done; A:Dirty(); A:Yield()
  end
  if complete and eligible and s.query.key and not s.stats[s.query.key] then A:RecordSnapshot(s.query.key,s.query.link,nil,'complete',s.market) end
  A.commitProgress=nil; A.scanProgress={processed=s.processed or s.pages*50,total=s.total,complete=complete and rejected==0 and not s.summarySkipped,rowsTruncated=s.rowsTruncated,summarySkipped=s.summarySkipped,reason=rejected>0 and 'limit' or reason,phase='done'}
  A:Changed()
  if rejected>0 then A:Notify(A:L('Storage limit: summaries not saved: ','Tárolási korlát: nem mentett összesítések: ')..rejected) end
  if s.rowsTruncated then A:Notify(A:L('Scan finished; showing the first ','Scan befejezve; megjelenítve az első ')..#s.rows..' / '..(s.processed or 0)..A:L(' offers. Narrow the search for trading.',' ajánlat. Kereskedéshez szűkítsd a keresést.')) end
  if s.summarySkipped then A:Notify(A:L('Scan finished; summary capacity excluded offers: ','Scan befejezve; összesítési kapacitáson kívüli ajánlat: ')..s.summarySkipped) end
  if s.callback and not s.query.find then A.jobs.commit=nil; s.callback(s,reason) end
 end) end
 local labels={complete=self:L('Search complete','Keresés kész'),paused=self:L('Paused; resume restarts verification','Szünetel; folytatáskor újraellenőrzés'),closed=self:L('Auction house closed; partial result','Aukciósház bezárva; részleges eredmény'),cancelled=self:L('Cancelled; partial result','Megszakítva; részleges eredmény'),timeout=self:L('No reliable response; partial result','Nincs megbízható válasz; részleges eredmény'),limit=self:L('Data limit reached; partial result','Adatkorlát elérve; részleges eredmény'),foreign=self:L('Another addon changed the query; search stopped','Másik addon megváltoztatta a keresést; leállítva'),found=self:L('Offer found; verify purchase','Ajánlat megtalálva; vásárlás ellenőrzése')}
 self.status=((reason=='complete' and not complete) and self:L('Scan incomplete: missing data','Hiányos scan: adatok hiányoznak') or labels[reason] or reason)..' | '..s.pages..self:L(' pages',' oldal')..' / '..(s.processed or #s.rows)..self:L(' rows',' sor')..(s.missing>0 and (' | '..s.missing..self:L(' missing',' hiányos')) or '')
 if s.callback and s.query.find then s.callback(s,reason) end
 self:Dirty()
end
function A:ScanTick()
 local s=self.scan; if not s then return end
 if not self.ah then self:StopScan('closed'); return end
 local now=GetTime()
 if s.query.fast then self:FastScanTick(s,now); return end
 if s.phase=='query' then
  if CanSendAuctionQuery() then
   local q=s.query; s.phase='waiting'; s.sentAt=now; s.eventAt=nil; s.fingerprint=nil; s.stableAt=nil
   self.sendingQuery=true
   if q.marketWatch and SortAuctionClearSort then SortAuctionClearSort("list") end
   s.context,s.offerSerial=self:OfferQuerySent(q,s.page)
   QueryAuctionItems(q.name,q.minLevel,q.maxLevel,q.invType,q.class,q.subclass,s.page,q.usable,q.quality,false)
   self.sendingQuery=false
   self:Trace('query',s.page..':'..q.name)
  elseif s.gateAt and now-s.gateAt>20 then self:StopScan('timeout') else s.gateAt=s.gateAt or now end
  return
 end
 if s.phase~='waiting' then return end
 if now-s.sentAt>12 then
  s.retries=s.retries+1
  if s.retries>2 then self:StopScan('timeout') else s.phase='query'; s.gateAt=now end
  return
 end
 if not s.eventAt or now-s.eventAt<0.25 or not CanSendAuctionQuery() then return end
 local batch,total=GetNumAuctionItems('list'); batch=batch or 0; total=total or 0
 if batch==0 and total>0 and s.page*50<total then return end
 if batch>50 then self:StopScan('foreign'); return end
 -- One count query, then a frozen tail of at most two pages. Never chase a growing AH.
 if s.query.marketWatch and not s.tailEnd then
  s.tailEnd=math.max(0,math.ceil(total/50)-1)
  s.tailStart=math.max(0,s.tailEnd-1)
  s.tailTotal=math.min(100,math.max(0,total-s.tailStart*50))
  if s.tailStart>0 then
   s.page=s.tailStart;s.phase='query';s.retries=0;s.gateAt=now;self:Dirty();return
  end
 end
 local page={}; local missing=0
 for i=1,batch do
  local row=self:ReadRow('list',i)
  if row then
   page[#page+1]=row
   if s.query.find and row.owner=='' and row.key==s.query.find.key and row.count==s.query.find.count then missing=missing+1 end
  else missing=missing+1 end
 end
 if missing>0 and now-s.sentAt<5 then return end
 local parts={tostring(total)}; for _,r in ipairs(page) do parts[#parts+1]=table.concat({r.key,r.count,r.minBid,r.buyout,r.bid,r.owner},':') end
 local fingerprint=table.concat(parts,'|')
 if s.fingerprint~=fingerprint then s.fingerprint=fingerprint; s.stableAt=now; return end
 if now-s.stableAt<0.15 then return end
 self:OfferPageAccepted(s)
 -- Identical neighbouring pages may be legitimate stacks. Keep multiplicity; never deduplicate by item/price.
 s.missing=s.missing+missing; s.pages=s.pages+1; s.total=s.query.marketWatch and s.tailTotal or total; s.processed=(s.processed or 0)+batch
 for _,row in ipairs(page) do
  row.page=s.page
  row.queryContext=s.context
  if not s.query.key or row.key==s.query.key then
   if s.query.find then
    if self:SamePurchase(row,s.query.find,s.query.bidOnly) then s.found=row;self:StopScan('found');return end
   else
    local st=s.stats[row.key]
    if not st then
     if s.itemCount<self.limits.items then
      st=self:StatsNew(); st.link=row.link
      st.exactName=s.query.name~='' and row.name:lower()==s.query.name:lower()
      s.stats[row.key]=st; s.itemCount=s.itemCount+1
     else s.summarySkipped=(s.summarySkipped or 0)+1 end
    end
    if st then self:StatsAdd(st,row) end
    if not s.query.full and not s.query.summaryOnly then
     if #s.rows<self.limits.rows then
      if not s.query.private and not s.query.find then
       s.browseHistory=s.browseHistory or {}
       local prior=s.browseHistory[row.key]
       if not prior then prior=self:BrowseHistory(row.key,s.market);s.browseHistory[row.key]=prior end
       row.browseHistory=prior
      end
      s.rows[#s.rows+1]=row
     else s.rowsTruncated=true end
    end
   end
  end
 end
 self.status=string.format('%s %d / ~%d | %ds',self:L('Page','Oldal'),s.pages,s.query.marketWatch and (s.tailEnd-s.tailStart+1) or math.max(1,math.ceil(total/50)),self:Now()-s.started)
 self:Dirty()
 if s.query.find then
  local nextPage=self:NextOfferPage(s,total)
  if not nextPage then self:StopScan('complete');return end
  s.page=nextPage;s.phase='query';s.retries=0;s.gateAt=now;return
 end
 if s.query.marketWatch and s.page>=s.tailEnd then self:StopScan('complete');return end
 if (s.page+1)*50>=total then self:StopScan('complete'); return end
 s.page=s.page+1; s.phase='query'; s.retries=0; s.gateAt=now
end
-- Explicit user stop: release the query AND its pending summary/callback work.
-- Completed per-item snapshots remain valid; unfinished summaries are discarded.
function A:StopSearch(paused)
 self.listPriceDue=nil;self.jobs.browseLocate=nil;self.jobs.offerSettle=nil
 if self.scan and self.scan.query.marketWatch and self.panels and self.panels.Market.autoRefresh then self.panels.Market.autoRefresh:SetChecked(false) end
 self.operationResult=nil
 local s=self.scan
 local resume=paused and s and not self.procurement and not s.query.private and not s.query.find and self:Copy(s.query) or nil
 self.listRefresh=nil
 if self.procurement then self:StopProcurement('cancelled') end
 if self.scan then self.scan.callback=nil; self:StopScan(paused and 'paused' or 'cancelled') end
 self.jobs.commit=nil; self.commitProgress=nil
 self.jobs.planner=nil; self.jobs.procurement=nil; self.readyBuy=nil
 self.paused=resume; if resume then resume.fast=nil end
 local last=self.scanProgress or {}
 self.scanProgress={processed=last.processed or 0,total=last.total,complete=false,reason=resume and 'paused' or 'cancelled',phase='stopped'}
 self:Notify(resume and self:L('Paused; resume restarts verification.','Szünetel; folytatáskor újraellenőrzés.') or self:L('Search stopped.','Keresés leállítva.'))
end
function A:ResumeScan()
 local q=self.paused; if q then self.paused=nil; self:StartScan(q) end
end
function A:RefreshList(name)
 local list=self.db.lists[name]; if not list then return end
 local queue={}; for _,e in ipairs(list) do queue[#queue+1]=self:Copy(e) end
 if self.scan or self.procurement or self.trade or self.jobs.commit then return self:Notify('busy') end
 local index=0; self.listResults={};self.listResultsName=name;self.listResultsMarket=self.marketKey or self:MarketKey(); self.listRefresh=true
 if self.panels and self.panels.Lists then self.panels.Lists.quote=nil;self.panels.Lists.quoteProgress=nil end
 local function advance()
  if not A.listRefresh then return end
  index=index+1; local e=queue[index]
  if not e then A.listRefresh=nil; A:Notify(A:L('Shopping list refresh complete.','Bevásárlólista frissítve.')); return end
  local link=e.link or A:ItemLink(e.key); local itemName=link and GetItemInfo(link)
  if not itemName then A.listRefresh=nil; A:Notify(A:L('Unknown item; open its tooltip and retry.','Ismeretlen tárgy; nyisd meg a tooltipjét és próbáld újra.')); return end
  A:StartScan({name=itemName,key=e.key,link=link},function(s,reason)
   local unit
   for _,row in ipairs(s.rows or {}) do
    if row.key==e.key and (row.buyout or 0)>0 and (row.count or 0)>0 then local price=row.buyout/row.count;if not unit or price<unit then unit=price end end
   end
   A.listResults[e.key]={at=A:Now(),complete=reason=='complete' and not s.rowsTruncated and (s.missing or 0)==0,unit=unit,rows=s.rows}
   A:Dirty()
   -- A list has bounded entries, but only the current list item retains raw offers.
   for k,v in pairs(A.listResults) do if k~=e.key then v.rows=nil end end
   if reason=='complete' then advance() else A.listRefresh=nil end
  end)
 end
 advance()
end
