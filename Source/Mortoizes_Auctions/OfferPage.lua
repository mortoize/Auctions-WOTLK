local A=MortoizesAuctions
local fields={'name','minLevel','maxLevel','invType','class','subclass','usable','quality'}
local function token(value)
 local s=tostring(value==nil and '' or value);return #s..':'..s
end
function A:OfferSortKey()
 local out={}
 if GetAuctionSort then
  for i=1,16 do
   local field,reverse=GetAuctionSort('list',i);if not field then break end
   out[#out+1]=token(field)..token(reverse and true or false)
  end
 end
 return table.concat(out)
end
function A:OfferContext(query)
 local params,parts={},{}
 for _,field in ipairs(fields) do
  local value=query[field]
  if field=='name' then value=tostring(value or '') elseif field=='usable' then value=value and true or false end
  params[field]=value;parts[#parts+1]=token(value)
 end
 local market=self.marketKey or self:MarketKey();local session=self.auctionSession or 0
 local sort=self:OfferSortKey()
 return {params=params,sort=sort,market=market,session=session,
  signature=token(market)..token(session)..token(sort)..table.concat(parts)}
end
function A:InvalidateOfferPage()
 self.offerSerial=(self.offerSerial or 0)+1
 self.nativeOfferPage=nil;self.spentOffers=nil;self.readyBuy=nil;self.offerPageDirty=nil
 self.jobs.offerSettle=nil
end
function A:OfferQuerySent(query,page)
 self:InvalidateOfferPage()
 local context=self:OfferContext(query)
 self.nativeOfferPage={context=context,page=page,serial=self.offerSerial}
 return context,self.offerSerial
end
function A:OfferPageAccepted(scan)
 local page=self.nativeOfferPage
 if page and page.serial==scan.offerSerial then page.accepted=true end
end
function A:OfferListEvent()
 self.offerPageDirty=true;self:Dirty()
end
function A:SamePurchase(a,b,bidOnly)
 if not a or not b or a.key~=b.key or a.count~=b.count or a.owner~=b.owner or a.owner=='' or a.buyout~=b.buyout then return false end
 if bidOnly==nil then bidOnly=(b.buyout or 0)==0 end
 if bidOnly then return a.minBid==b.minBid and a.bid==b.bid end
 return a.buyout>0 and a.bid<a.buyout
end
function A:OfferIdentity(row)
 return token(row.key)..token(row.count)..token(row.buyout)..token(row.owner)
end
function A:ReadOfferPage()
 local count=GetNumAuctionItems('list') or 0
 if count>50 then return {} end
 local rows,counts={},{}
 local location=self.nativeOfferPage
 for i=1,count do
  local row=self:ReadRow('list',i)
  if row then
   if location and location.accepted then row.queryContext=location.context;row.page=location.page end
   rows[#rows+1]=row
   local id=self:OfferIdentity(row);counts[id]=(counts[id] or 0)+1
  end
 end
 for id,spent in pairs(self.spentOffers or {}) do
  if spent.serial~=(self.offerSerial or 0) or (counts[id] or 0)<=spent.remaining then self.spentOffers[id]=nil end
 end
 return rows,counts
end
function A:OfferBlocked(row)
 local record=self.spentOffers and self.spentOffers[self:OfferIdentity(row)]
 return record and record.serial==(self.offerSerial or 0)
end
function A:MarkBoughtOffer(trade)
 if trade.offerSerial~=(self.offerSerial or 0) then return end
 self.spentOffers=self.spentOffers or {}
 self.spentOffers[self:OfferIdentity(trade.row)]={serial=trade.offerSerial,
  remaining=math.max(0,(trade.offerOccurrences or 1)-1),at=GetTime()}
 self.offerPageDirty=true
end
function A:OfferLocateQuery(row,bidOnly)
 local q={name=row.name,key=row.key,find=self:Copy(row),bidOnly=bidOnly}
 local context=row.queryContext
 if context and context.session==(self.auctionSession or 0) and context.market==(self.marketKey or self:MarketKey())
  and context.sort==self:OfferSortKey() and self:Now()-(row.at or 0)>=0 and self:Now()-(row.at or 0)<=600
  and self:Integer(row.page,0,1000000) then
  for _,field in ipairs(fields) do q[field]=context.params[field] end
  q.preferredPage=row.page
 end
 return q
end
-- Preferred pages are a fast path. Exhaustive fallback preserves the existing
-- ability to find a selected auction anywhere in the matching search.
function A:NextOfferPage(scan,total)
 scan.visitedPages=scan.visitedPages or {}
 scan.visitedPages[scan.page]=true
 local last=math.max(0,math.ceil(total/50)-1)
 local preferred=scan.query.preferredPage
 if preferred then
  for _,page in ipairs({math.min(preferred,last),preferred-1,preferred+1}) do
   if page>=0 and page<=last and not scan.visitedPages[page] then return page end
  end
 end
 local page=scan.findCursor or 0
 while page<=last and scan.visitedPages[page] do page=page+1 end
 scan.findCursor=page+1
 if page<=last then return page end
end
function A:OfferPageTick()
 if not self.offerPageDirty or self.scan or self.trade or self.jobs.procurement or self.jobs.offerSettle then return end
 self.offerPageDirty=nil
 local ready=self.readyBuy
 if not ready then return end
 local live=self:LiveBrowseOffer(ready.row,ready.row.index,ready.bidOnly)
 if live then
  ready.row=live
 else
  self.readyBuy=nil
  local q=ready.procurement
  if q and self.procurement==q then
   self:PrepareBuy(q.rows[q.index],ready.bidOnly,false,q)
  elseif self.view=='Buy' and self.selected then
   self:PrepareBuy(self.selected,ready.bidOnly,false,nil,self.selected)
  end
 end
 self:Dirty()
end

