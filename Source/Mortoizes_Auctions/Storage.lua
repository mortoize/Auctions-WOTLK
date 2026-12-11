local A=MortoizesAuctions
-- One RAM-only count for the currently owned ledger. Native state writers below
-- invalidate it before handing control to another consumer. Unknown iterators
-- and legacy/metatable/sparse records keep the original live scan.
local ledgerIPairs=ipairs
local pendingDB,pendingLedger,pendingCount,pendingLength
local function clearPendingCount()
 pendingDB,pendingLedger,pendingCount,pendingLength=nil,nil,nil,nil
end
function A:InvalidateLedgerPending()
 clearPendingCount()
end
function A:SetLedgerState(row,state)
 local before=row.state
 row.state=state
 if (before=='pending')~=(state=='pending') then clearPendingCount() end
end
local function countPending(self)
 local ledger=self.db.ledger;local n=#ledger
 if pendingDB==self.db and pendingLedger==ledger and pendingLength==n and ipairs==ledgerIPairs then return pendingCount end
 clearPendingCount()
 local count,visited=0,0
 local plain=ipairs==ledgerIPairs and getmetatable(self.db)==nil and getmetatable(ledger)==nil
 for i,row in ipairs(ledger) do
  if row.state=='pending' then count=count+1 end
  visited=i
  if getmetatable(row)~=nil then plain=false end
 end
 if plain and visited==n then pendingDB,pendingLedger,pendingCount,pendingLength=self.db,ledger,count,n end
 return count
end
-- Earlier versions kept exact means for the two most recent complete observations.
-- Only attach a legacy mean to the day it actually described.
local function restoreDailyMeans(it)
 local days=it.days or {}
 for i=#days,math.max(1,#days-1),-1 do
  local d=days[i]
  if not d[7] then
   if it.completeAt and math.floor(it.completeAt/86400)==d[1] then d[7]=it.average
   elseif it.previousAt and math.floor(it.previousAt/86400)==d[1] then d[7]=it.previousAverage end
  end
 end
end
function A:InitStorage()
 local db=MortoizesAuctionsDB
 if type(db)~='table' then db={} end
 if db.schema and db.schema~=1 then error('Mortoizes Auctions: unsupported database version; data was not reset.') end
 db.schema=1
 for _,k in ipairs({'settings','markets','ledger','summaries','searches','lists','rules','groups','characters','mailMarks'}) do if type(db[k])~='table' then db[k]={} end end
 for k,v in pairs(self.defaults) do if db.settings[k]==nil then db.settings[k]=v end end
 db.settings.days=self:Integer(db.settings.days,7,90) or 30
 db.settings.staleDays=self:Integer(db.settings.staleDays,30,180) or 90
 db.settings.ledgerDays=self:Integer(db.settings.ledgerDays,30,180) or 90
 db.settings.months=self:Integer(db.settings.months,1,12) or 12
 db.settings.budget=self:Integer(db.settings.budget,1,4) or 2
 db.settings.bidDiscount=self:Integer(db.settings.bidDiscount,0,99) or self.defaults.bidDiscount
 db.serial=tonumber(db.serial) or 0
 self.db=db; MortoizesAuctionsDB=db
 self:InvalidateLedgerPending()
 self.itemCount,self.pointCount=0,0
 for _,m in pairs(db.markets) do for _,it in pairs(m.items or {}) do restoreDailyMeans(it); self.itemCount=self.itemCount+1; self.pointCount=self.pointCount+#(it.days or {}) end end
 -- Legacy row counters had neither an observation time nor a verified recipient.
 for _,list in pairs(db.lists) do
  for _,row in ipairs(list) do row.pendingBuy=nil;row.pendingStock=nil end
 end
 self.results={}
end
function A:Market(create,key)
 key=key or self.marketKey or self:MarketKey()
 local m=self.db.markets[key]
 if not m and create then
  if self:Count(self.db.markets)>=self.limits.markets then return nil,'market-limit' end
  m={items={},seen=self:Now()}; self.db.markets[key]=m
 end
 return m
end
function A:RecordSnapshot(key,link,stats,coverage,marketKey)
 local m,err=self:Market(true,marketKey); if not m then return nil,err end
 local it=m.items[key]; local now=self:Now(); local day=math.floor(now/86400)
 if not it then
  if self.itemCount>=self.limits.items then return nil,'item-limit' end
  it={days={}}; m.items[key]=it; self.itemCount=self.itemCount+1
 end
 local priorMinimum=it.completeMinimum or (it.coverage=='complete' and it.minimum)
 local priorAt=it.completeAt or (it.coverage=='complete' and it.lastSeen)
 it.link=(link or it.link or ''):sub(1,400); it.lastChecked=now; it.coverage=coverage; m.seen=now
 it.available=stats and stats.count>0 or false
 if not stats or stats.count==0 then return true end
 it.previousMinimum=priorMinimum;it.previousAverage=it.average;it.previousAt=priorAt
 it.lastSeen=now; it.minimum=stats.minimum; it.quantity=stats.quantity; it.auctions=stats.count
 -- Only complete broad scans / exact unfiltered item searches update history.
 if coverage~='complete' then return true end
 it.completeMinimum=stats.minimum;it.average=stats.total and stats.quantity>0 and stats.total/stats.quantity or nil;it.completeAt=now
 local days=it.days; local last=days[#days]
 if not last or last[1]~=day then
  if self.pointCount>=self.limits.points then return nil,'point-limit' end
  last={day,stats.reference,stats.minimum,stats.count,stats.quantity,1}; days[#days+1]=last; self.pointCount=self.pointCount+1
 else
  -- One daily reference: replace with latest complete observation, do not weight by scan frequency.
  last[2],last[3],last[4],last[5],last[6]=stats.reference,math.min(last[3],stats.minimum),stats.count,stats.quantity,last[6]+1
 end
 last[7]=it.average
 while #days>self.db.settings.days do table.remove(days,1); self.pointCount=self.pointCount-1 end
 return true
end
function A:Reference(key,marketKey)
 local m=self:Market(false,marketKey); local it=m and m.items[key]; if not it then return end
 local values={}; local cutoff=math.floor(self:Now()/86400)-self.db.settings.days+1
 for _,d in ipairs(it.days) do if d[1]>=cutoff and d[2] then values[#values+1]=d[2] end end
 table.sort(values); local n=#values; local value
 if n>0 then value=n%2==1 and values[(n+1)/2] or (values[n/2]+values[n/2+1])/2 end
 return value,it,n
end
-- One equally weighted observation per day. Within a snapshot each unit carries equal weight.
function A:BrowseHistory(key,marketKey)
 local median,it,medianDays=self:Reference(key,marketKey)
 local sum,count=0,0
 if it then
  local cutoff=math.floor(self:Now()/86400)-self.db.settings.days+1
  for _,day in ipairs(it.days) do
   if day[1]>=cutoff and day[7] and day[7]>0 then sum=sum+day[7];count=count+1 end
  end
 end
 return {history=median,historyDays=medianDays or 0,average=count>0 and sum/count or nil,averageDays=count}
end
function A:NewEntry(kind,fields)
 if #self.db.ledger>=self.limits.logs then self:Maintain(); return nil,'ledger-limit' end
 local pending=countPending(self)
 if pending>=self.limits.pending then return nil,'pending-limit' end
 self.db.serial=self.db.serial+1
 local r={id=self.db.serial,kind=kind,state='pending',at=self:Now(),character=self:Character(),market=self.marketKey or self:MarketKey()}
 for k,v in pairs(fields or {}) do r[k]=v end
 self.db.ledger[#self.db.ledger+1]=r
 if pendingDB==self.db and pendingLedger==self.db.ledger and #pendingLedger==pendingLength+1 then
  pendingLength=pendingLength+1;pendingCount=pendingCount+(r.state=='pending' and 1 or 0)
 else clearPendingCount() end
 self:Changed()
 return r
end
function A:Aggregate(r)
 local month=date('!%Y-%m',r.at)
 local key=r.character..'|'..month
 local s=self.db.summaries[key]
 if not s then
  if self:Count(self.db.summaries)>=self.limits.aggregates then return false end
  s={at=r.at,count=0,income=0,outgo=0,fees=0,unknown=0}; self.db.summaries[key]=s
 end
 s.count=s.count+1
 if r.state=='confirmed' then
  if r.kind=='sale' then s.income=s.income+(r.price or 0)-(r.fee or 0); s.fees=s.fees+(r.fee or 0)
  elseif r.kind=='buy' then s.outgo=s.outgo+(r.price or 0)
  end
 else s.unknown=s.unknown+1 end
 return true
end
function A:Maintain()
 if self.jobs.maintenance then return end
 self:Job('maintenance',function()
  local now=A:Now(); local cutoff=math.floor(now/86400)-A.db.settings.days+1; local removed=0
  -- Yield between complete item mutations: reload cannot persist half-compacted arrays.
  for _,mk in ipairs(A:Keys(A.db.markets)) do
   local m=A.db.markets[mk]
   for _,key in ipairs(A:Keys(m.items)) do
    local it=m.items[key]
    if now-(it.lastSeen or it.lastChecked or 0)>A.db.settings.staleDays*86400 then
     A.pointCount=A.pointCount-#it.days; A.itemCount=A.itemCount-1; m.items[key]=nil; removed=removed+1
    else
     local keep={}; for _,d in ipairs(it.days) do if d[1]>=cutoff then keep[#keep+1]=d else A.pointCount=A.pointCount-1; removed=removed+1 end end
     it.days=keep
    end
    A:Yield()
   end
   if not next(m.items) and now-(m.seen or 0)>86400 then A.db.markets[mk]=nil end
  end
  for k,s in pairs(A.db.summaries) do if now-s.at>A.db.settings.months*31*86400 then A.db.summaries[k]=nil end end
  local i=1
  while i<=#A.db.ledger do
   while A.jobs.mail do A:Yield() end
   local r=A.db.ledger[i]
   if r.state=='pending' and now-r.at>40*86400 then A:SetLedgerState(r,'uncertain') end
   if r.state~='pending' and now-r.at>A.db.settings.ledgerDays*86400 then
    -- Aggregate + source removal are one non-yielding operation. Swap-delete avoids front-shifting.
    if A:Aggregate(r) then local n=#A.db.ledger; A.db.ledger[i]=A.db.ledger[n]; A.db.ledger[n]=nil; A:InvalidateLedgerPending(); removed=removed+1 else i=i+1 end
   else i=i+1 end
   A:Yield()
  end
  for _,k in ipairs(A:Keys(A.db.mailMarks)) do local v=A.db.mailMarks[k]; if v and now-v.at>40*86400 then A.db.mailMarks[k]=nil end; A:Yield() end
  for k,c in pairs(A.db.characters) do if now-(c.seen or 0)>180*86400 then A.db.characters[k]=nil end end
  A.db.lastClean={at=now,removed=removed}; A:Trace('maintenance',removed); A:Changed()
 end)
end
function A:Purge(which)
 if self.scan or self.trade or next(self.jobs) then return self:Notify(self:L('Wait for active work to finish.','Várd meg az aktív feldolgozás végét.')) end
 if which=='cache' then self.results={}; self.selected=nil; self.plan=nil; self.listResults=nil; self.paused=nil; self.readyBuy=nil
 elseif which=='market' then local m=self:Market(false); if m then for _,it in pairs(m.items) do self.itemCount=self.itemCount-1; self.pointCount=self.pointCount-#it.days end end; self.db.markets[self.marketKey or self:MarketKey()]=nil
 elseif which=='history' then self.db.markets={}; self.itemCount=0; self.pointCount=0
 elseif which=='ledger' then self.db.ledger={}; self.db.summaries={}; self:InvalidateLedgerPending() -- mail dedup marks intentionally survive manual ledger clearing.
 end
 self.marketView=nil; self.ledgerView=nil; self:Changed()
end
function A:StorageSummary()
 local kb=0; if UpdateAddOnMemoryUsage then UpdateAddOnMemoryUsage(); kb=GetAddOnMemoryUsage('Mortoizes_Auctions') or 0 end
 return string.format('%s: %d/%d | %s: %d/%d | %s: %d/%d | %.1f KiB',self:L('Items','Tárgyak'),self.itemCount,self.limits.items,self:L('History points','Árpontok'),self.pointCount,self.limits.points,self:L('Ledger','Napló'),#self.db.ledger,self.limits.logs,kb)
end
-- Only a confirmed transaction can create an unobserved delivery. A complete
-- mailbox observation and bag arrivals independently bound the same delivery.
function A:ListIncoming(key)
 local c=self.db.characters[self:Character()]
 local incoming=c and c.listIncoming
 local r=incoming and incoming[key]
 if not r then return 0,0 end
 local age=self:Now()-r.at
 if age<0 or age>=(r.inbox and 30*86400 or 3600) then incoming[key]=nil;return 0,0 end
 local qty=math.min(r.remaining,r.inbox or r.remaining)
 return qty,math.min(qty,r.seen or 0)
end
function A:RecordListPurchase(key,count)
 local c=self.db.characters[self:Character()]
 if not c then return end
 local pending,seen=self:ListIncoming(key)
 c.listIncoming=c.listIncoming or {}
 c.listIncoming[key]={remaining=pending+count,seen=seen,at=self:Now()}
end
function A:SnapshotBags(bank)
 local char=self:Character(); local c=self.db.characters[char]
 if not c then if self:Count(self.db.characters)>=self.limits.characters then return end; c={}; self.db.characters[char]=c end
 local items={}; local function read(bag)
  for slot=1,GetContainerNumSlots(bag) do
   local link=GetContainerItemLink(bag,slot); local key=A:Key(link)
   if key then local _,n=GetContainerItemInfo(bag,slot); items[key]=(items[key] or 0)+(n or 0) end
  end
 end
 if bank then read(-1); for bag=5,11 do read(bag) end else for bag=0,4 do read(bag) end end
 -- Confirmed AH purchases arrive by mail. Retire the credit as stock arrives.
 if not bank then
  for key,r in pairs(c.listIncoming or {}) do
   local gain=math.max(0,(items[key] or 0)-((c.bags or {})[key] or 0))
   r.remaining=math.max(0,r.remaining-gain)
   if self:ListIncoming(key)==0 then c.listIncoming[key]=nil end
  end
 end
 if not bank and c.professionPending then
  for key,pending in pairs(c.professionPending) do
   local received=math.max(0,(items[key] or 0)-((c.bags or {})[key] or 0))
   local left=pending-received
   local at=c.professionPendingAt and c.professionPendingAt[key]
   if at and self:Now()-at>=30*86400 then left=0 end
   c.professionPending[key]=left>0 and left or nil
   if left<=0 and c.professionPendingAt then c.professionPendingAt[key]=nil end
  end
 end
 self.workshopStockCache=nil
 if self.queueSupplies then self.queueSupplies.dirty=true end
 c[bank and 'bank' or 'bags']=items; c[bank and 'bankAt' or 'bagsAt']=self:Now(); c.seen=self:Now()
end
function A:Have(key,scope)
 local c=self.db.characters[self:Character()] or {}; local n=(c.bags or {})[key] or 0
 if scope=='bank' or scope=='all' then n=n+((c.bank or {})[key] or 0) end
 if scope=='all' then for char,x in pairs(self.db.characters) do if char~=self:Character() and char:match('^(.-)/')==GetRealmName() then n=n+((x.bags or {})[key] or 0)+((x.bank or {})[key] or 0) end end end
 -- Only confirmed purchases not yet reconciled with a mail/bag observation are presented separately.
 return n
end
function A:SaveList(name,entries)
 name=tostring(name or ''):sub(1,64); if name=='' then return false end
 if not self.db.lists[name] and self:Count(self.db.lists)>=self.limits.lists then return false end
 if #entries>self.limits.listItems then return false end
 self.db.lists[name]=self:Copy(entries); return true
end

-- Display-only fallback outside AH. Never used for executable purchase quotes.
function A:TooltipReference(key)
 local market=self.marketKey or self:MarketKey()
 local value,item,days=self:Reference(key,market)
 if item and (value or item.minimum) then return value,item,days,market end
 if self.ah or self.db.settings.market~='auto' then return value,item,days,market end
 local prefix=GetRealmName()..'/';local bestAt
 for candidate in pairs(self.db.markets) do
  if candidate:sub(1,#prefix)==prefix then
   local v,it,n=self:Reference(key,candidate)
   if it and (v or it.minimum) then
    local at=it.lastSeen or it.lastChecked or 0
    if not bestAt or at>bestAt or (at==bestAt and candidate<market) then value,item,days,market,bestAt=v,it,n,candidate,at end
   end
  end
 end
 return value,item,days,market
end
