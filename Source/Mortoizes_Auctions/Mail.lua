local A=MortoizesAuctions
-- A mail-job-local coarse index; saved financial fields remain the only truth.
local mailIPairs,mailPairs,mailCharacter,mailRealm,mailUnit=ipairs,pairs,A.Character,GetRealmName,UnitName
-- Secure status does not prove a query is unhooked. Preserve every native
-- GetItemInfo call, including secure post-hooks and metadata recovery.
local function invoiceIndexUsable(owner,index)
 return owner.db==index.db and owner.db.ledger==index.ledger and
  ipairs==mailIPairs and owner.Character==mailCharacter and GetRealmName==mailRealm and UnitName==mailUnit and
  getmetatable(index.ledger)==nil and #index.ledger>=index.n and #index.ledger<=10000
end
local function addInvoiceIndex(index,i,row)
 if type(row)~='table' or getmetatable(row)~=nil then return false end
 -- Own writers only close invoiced rows. Pending rows remain candidates: native
 -- trade completion can make them eligible while the mail job is suspended.
 if row.invoiced~=true and (row.kind=='buy' or row.kind=='bid' or row.kind=='post') then
  local price=row.price
  if type(price)~='number' or price~=price or price==math.huge or price==-math.huge then return false end
  local bucket
  if row.kind=='post' then bucket=index.sellers
  else bucket=index.buyers[price];if not bucket then bucket={};index.buyers[price]=bucket end end
  bucket[#bucket+1]=i
 end
 index.n=i;return true
end
local function invoiceMatches(owner,g,row)
 if row.character==owner:Character() and not row.invoiced and (row.state=='confirmed' or row.state=='uncertain' or row.state=='partial') then
  if g.typ=='buyer' and (row.kind=='buy' or row.kind=='bid') and row.price==g.bid and (not g.key or row.key==g.key) and (not g.count or row.count==g.count) and GetItemInfo(row.link)==g.name then return true
  elseif g.typ=='seller' and row.kind=='post' and (row.price==0 or row.price>=g.bid) and (row.minBid or 0)<=g.bid and GetItemInfo(row.link)==g.name and (row.posted or 0)>(row.sold or 0) then return true end
 end
 return false
end
local function scanInvoiceLegacy(owner,g,ledger,from,matched,candidates,build,boundIterator)
 local iter,state= (boundIterator or ipairs)(ledger)
 for i,row in iter,state,from do
  if row.character==owner:Character() and not row.invoiced and (row.state=='confirmed' or row.state=='uncertain' or row.state=='partial') then
   if g.typ=='buyer' and (row.kind=='buy' or row.kind=='bid') and row.price==g.bid and (not g.key or row.key==g.key) and (not g.count or row.count==g.count) and GetItemInfo(row.link)==g.name then matched=row;candidates=candidates+1
   elseif g.typ=='seller' and row.kind=='post' and (row.price==0 or row.price>=g.bid) and (row.minBid or 0)<=g.bid and GetItemInfo(row.link)==g.name and (row.posted or 0)>(row.sold or 0) then matched=row;candidates=candidates+1 end
  end
  if build and not addInvoiceIndex(build,i,row) then build=nil end
  if i%128==0 then owner:Yield() end
 end
 return matched,candidates,build
end
local function scanInvoice(owner,g,index)
 local matched,candidates=nil,0;local ledger=owner.db.ledger
 if index and not invoiceIndexUsable(owner,index) then index=false end
 if not index then
  local build
  if index==nil and getmetatable(ledger)==nil and #ledger<=10000 and ipairs==mailIPairs and owner.Character==mailCharacter and GetRealmName==mailRealm and UnitName==mailUnit then
   build={db=owner.db,ledger=ledger,n=0,buyers={},sellers={}}
  end
  matched,candidates,build=scanInvoiceLegacy(owner,g,ledger,0,matched,candidates,build)
  if build and invoiceIndexUsable(owner,build) and build.n==#ledger then index=build else index=false end
  return matched,candidates,index
 end
 local dense
 if g.typ=='buyer' then dense=index.buyers[g.bid] else dense=index.sellers end
 if dense and #dense*2>=#ledger then
  -- This known lower bound is already dense. Native traversal sees new tails
  -- itself; defer index extension until a selective query actually needs it.
  matched,candidates=scanInvoiceLegacy(owner,g,ledger,0,matched,candidates,nil,mailIPairs)
  if not invoiceIndexUsable(owner,index) then index=false end
  return matched,candidates,index
 end
 local last,cursor,visited=0,1,0
 while true do
  if not invoiceIndexUsable(owner,index) then
   matched,candidates=scanInvoiceLegacy(owner,g,ledger,last,matched,candidates,nil,mailIPairs)
   return matched,candidates,false
  end
  local valid=true
  while index.n<#ledger do
   local i=index.n+1
   if not addInvoiceIndex(index,i,ledger[i]) then valid=false;break end
   if i%128==0 then owner:Yield() end
   if not invoiceIndexUsable(owner,index) then valid=false;break end
  end
  if not valid then
   matched,candidates=scanInvoiceLegacy(owner,g,ledger,last,matched,candidates,nil,mailIPairs)
   return matched,candidates,false
  end
  local bucket
  if g.typ=='buyer' then bucket=index.buyers[g.bid] else bucket=index.sellers end
  -- A dense bucket provides no useful exclusion. Keep direct traversal rather
  -- than adding an index/identity dispatch for essentially every source row.
  if last==0 and bucket and #bucket*2>=#ledger then
   matched,candidates=scanInvoiceLegacy(owner,g,ledger,0,matched,candidates,nil,mailIPairs)
   if not invoiceIndexUsable(owner,index) then index=false end
   return matched,candidates,index
  end
  local i=bucket and bucket[cursor]
  if not i then return matched,candidates,index end
  cursor=cursor+1;last=i
  local row=ledger[i]
  if invoiceMatches(owner,g,row) then matched=row;candidates=candidates+1 end
  visited=visited+1;if visited%128==0 then owner:Yield() end
 end
end

function A:ReadMail()
 if not self.mailOpen then return end
 local n,total=GetInboxNumItems()
 local char=self.db.characters[self:Character()]
 local incoming=char and char.listIncoming or {}
 local tracked={}
 for _,list in pairs(self.db.lists) do
  if list.recipe or (list.importSignature or ''):match('^recipe:') then
   for _,row in ipairs(list) do tracked[row.key]=true end
  end
 end
 local counts=(next(incoming) or next(tracked)) and {} or nil
 local purchases={}
 local completeInbox=self.inboxUpdated and n~=nil and n==total and n<=1000
 local groups={}; local now=self:Now(); local incomplete=false
 for i=1,math.min(n or 0,1000) do
  local _,_,sender,subject,money,cod,days,itemCount=GetInboxHeaderInfo(i)
  local typ,name,other,bid,buyout,deposit,fee=GetInboxInvoiceInfo(i)
  if counts then
   if not subject then completeInbox=false end
   if itemCount and itemCount~=0 and (cod or 0)==0 then
    local resolved=0
    for slot=1,ATTACHMENTS_MAX_RECEIVE or 16 do
     local key=self:Key(GetInboxItemLink(i,slot))
     if key then
      local _,_,quantity=GetInboxItem(i,slot)
      if not quantity or quantity<=0 then completeInbox=false
      else
       resolved=resolved+1
       if incoming[key] or tracked[key] then
        counts[key]=(counts[key] or 0)+quantity
        if typ=='buyer' then purchases[key]=(purchases[key] or 0)+quantity end
       end
      end
     end
    end
    if resolved<(tonumber(itemCount) or 1) then completeInbox=false end
   end
  end
  if not typ or ((typ=='seller' or typ=='buyer') and (not name or not bid or bid<=0 or not other or other=='')) then incomplete=true end
  if (typ=='seller' or typ=='buyer') and name and bid and bid>0 and other and other~='' and sender and subject then
   local link=GetInboxItemLink(i,1); local key=self:Key(link)
   local _,_,count=GetInboxItem(i,1)
   -- Money and attachments change when collected; they are not invoice identity.
   local fingerprint=table.concat({self:Character(),typ,sender,subject,name,other or '',bid,buyout or 0,deposit or 0,fee or 0},'|'):sub(1,1000)
   local g=groups[fingerprint]
   if not g then g={n=0,typ=typ,name=name,other=other,bid=bid,buyout=buyout,deposit=deposit,fee=fee,money=money,key=key,link=link,count=count}; groups[fingerprint]=g end
   g.n=g.n+1
  end
 end
 if char and counts and completeInbox then
  self:SnapshotBags(false)
  char.listIncoming=incoming
  -- Recover real uncollected auction mail even for lists saved before beta43.
  for key,qty in pairs(purchases) do
   if not incoming[key] then incoming[key]={remaining=qty,at=now,inbox=qty} end
  end
  for key,r in pairs(incoming) do
   local inMail=counts[key] or 0
   r.seen=inMail
   if not r.inbox and now-r.at<60 and inMail<r.remaining then
    local retry=GetTime()+math.max(1,60-(now-r.at))
    self.mailDue=math.min(self.mailDue or retry,retry);self.driver:Show()
   elseif inMail==0 then incoming[key]=nil
   else r.inbox=inMail end
  end
  self:Dirty()
 end
 if (incomplete or (counts and not completeInbox)) and (self.mailRetries or 0)<5 then self.mailRetries=(self.mailRetries or 0)+1; self.mailDue=GetTime()+1; self.driver:Show() end
 self:Job('mail',function()
 local candidateIndex;local remaining=0
 if pairs==mailPairs and getmetatable(self.db.mailMarks)==nil then
  for fp,g in pairs(groups) do
   local mark=self.db.mailMarks[fp]
   if mark and (type(mark)~='table' or getmetatable(mark)~=nil or type(mark.seen)~='number') then remaining=0;break end
   remaining=remaining+math.max(0,g.n-(mark and mark.seen or 0));if remaining>=8 then break end
  end
 end
 if remaining<8 then candidateIndex=false end
 local markIndex=0
 for _,fp in ipairs(self:Keys(self.db.mailMarks)) do
  local mark=self.db.mailMarks[fp]
  if mark and fp:sub(1,#self:Character()+1)==self:Character()..'|' and not groups[fp] then mark.ambiguous=true end
  markIndex=markIndex+1; if markIndex%128==0 then self:Yield() end
 end
 for fp,g in pairs(groups) do
  local mark=self.db.mailMarks[fp]
  if not mark then
   if self:Count(self.db.mailMarks)>=self.limits.logs then self:Notify(self:L('Mail identity limit reached; invoice not booked.','Levélazonosító-korlát elérve; a számla nincs könyvelve.')); return end
   mark={at=now,seen=0}; self.db.mailMarks[fp]=mark
  end
  if g.n<mark.seen then mark.ambiguous=true end
  if mark.ambiguous and g.n<=mark.seen and not mark.warned then mark.warned=true; self:Trace('mail-ambiguous','Identical replacement invoice cannot be proven new'); self:Notify(self:L('Some identical invoices cannot be distinguished; totals may be incomplete.','Egyes azonos számlák nem különböztethetők meg; az összesítés hiányos lehet.')) end
  -- Identical invoice sets are a multiset. Across sessions an indistinguishable replacement
  -- cannot be proved new: retain the high-water multiplicity rather than invent a sale.
  for occurrence=mark.seen+1,g.n do
   local matched,candidates;local directDense
   if candidateIndex and invoiceIndexUsable(self,candidateIndex) then
    local bucket
    if g.typ=='buyer' then bucket=candidateIndex.buyers[g.bid] else bucket=candidateIndex.sellers end
    directDense=bucket and #bucket*2>=#self.db.ledger
   end
   if candidateIndex==false or directDense then
    -- Dense/small/unsupported jobs keep the native direct traversal.
    matched,candidates=nil,0
    for i,r in ipairs(self.db.ledger) do
     if r.character==self:Character() and not r.invoiced and (r.state=='confirmed' or r.state=='uncertain' or r.state=='partial') then
      if g.typ=='buyer' and (r.kind=='buy' or r.kind=='bid') and r.price==g.bid and (not g.key or r.key==g.key) and (not g.count or r.count==g.count) and GetItemInfo(r.link)==g.name then matched=r; candidates=candidates+1
      elseif g.typ=='seller' and r.kind=='post' and (r.price==0 or r.price>=g.bid) and (r.minBid or 0)<=g.bid and GetItemInfo(r.link)==g.name and (r.posted or 0)>(r.sold or 0) then matched=r; candidates=candidates+1 end
     end
     if i%128==0 then self:Yield() end
    end
    if directDense and not invoiceIndexUsable(self,candidateIndex) then candidateIndex=false end
   else
    matched,candidates,candidateIndex=scanInvoice(self,g,candidateIndex)
   end
   if g.typ=='buyer' and candidates==1 then
    matched.invoiced=true; matched.deliveredAt=now; self:SetLedgerState(matched,'confirmed')
    if matched.kind=='bid' then matched.kind='buy'; matched.bidWon=true end
   else
    local ambiguous=g.typ=='buyer' and candidates>1
    local entry=self:NewEntry(g.typ=='seller' and 'sale' or 'buy',{state=ambiguous and 'uncertain' or 'confirmed',key=g.key,link=g.link,name=g.name,count=g.count,price=g.bid,fee=g.fee or 0,deposit=g.deposit or 0,mailMoney=g.money,market=GetRealmName()..'/Unknown',source='invoice',match=ambiguous and 'ambiguous-existing-purchases' or 'unresolved',invoiced=true})
    if not entry then return end
    if candidates==1 and g.typ=='seller' then
     entry.key=matched.key; entry.link=matched.link; entry.count=matched.stack; entry.postId=matched.id; entry.market=matched.market; entry.match='unique-candidate'
     matched.sold=(matched.sold or 0)+1; if matched.sold>=(matched.posted or matched.stacks) then matched.invoiced=true end
    end
   end
   mark.seen=occurrence
  end
  mark.at=now
  self:Yield()
 end
 self:Changed()
 end)
end
function A:InstallHooks()
 if self.hooks then return end; self.hooks=true
 if hooksecurefunc then
  hooksecurefunc('QueryAuctionItems',function()
   if not A.sendingQuery then A:InvalidateOfferPage() end
   if A.scan and not A.sendingQuery then A:StopScan('foreign') end
   if not A.sendingQuery then A.readyBuy=nil end
  end)
  hooksecurefunc('ClickAuctionSellItemButton',function()
   -- Sell identity is only trusted when loaded by our own bag selection.
   if not A.loadingSell and A.sell then A:ClearSellSelection() end
  end)
  if ChatEdit_InsertLink then hooksecurefunc('ChatEdit_InsertLink',function(link)
   local chat=ChatEdit_GetActiveWindow and ChatEdit_GetActiveWindow()
   if (chat and chat:IsShown()) or (ChatFrameEditBox and ChatFrameEditBox:IsShown()) then return end
   if A:InsertSearchLink(link) then return end
   if A:Key(link) and A.itemEdit and A.itemEdit:IsShown() and A.window and A.window:IsShown() then A.itemEdit:SetText(link) end
  end) end
  if HandleModifiedItemClick then hooksecurefunc('HandleModifiedItemClick',function(link)
   if IsModifiedClick and IsModifiedClick('CHATLINK') then A:InsertSearchLink(link) end
  end) end
  for _,name in ipairs({'SortAuctionItems','SortAuctionApplySort','SortAuctionClearSort','SortAuctionSetSort'}) do if _G[name] then hooksecurefunc(name,function(list)
   if list=='list' and not A.sendingQuery then A:InvalidateOfferPage();if A.scan then A:StopScan('foreign') end end
  end) end end
  for _,name in ipairs({'PlaceAuctionBid','StartAuction','CancelAuction'}) do hooksecurefunc(name,function()
   if A.trade and not A.writingTrade then A:FinishTrade('uncertain',A:L('Another auction action intervened','Másik aukciós művelet történt közben')) end
  end) end
 end
 for _,tooltipName in ipairs({'GameTooltip','ItemRefTooltip'}) do
 local tooltip=_G[tooltipName]
 if tooltip and tooltip.HookScript then
  tooltip:HookScript('OnTooltipSetItem',function(tip)
   if not A.db or A.inTooltip then return end
   local _,link=tip:GetItem(); local key=A:Key(link); if not key then return end
   local signature=key..':'..(A.marketKey or A:MarketKey())
   if tip.maucSignature==signature then return end
   tip.maucSignature=signature; A.inTooltip=true
   if A.db.settings.workshopTooltips~=false then
    local detail=A:WorkshopItemText(key,true);if detail~='' then tip:AddLine(detail,.75,.87,1,true) end
   end
   if not A.db.settings.tooltip then A.inTooltip=false;return end
   local value,it,n,priceMarket=A:TooltipReference(key)
   if it then
    tip:AddLine(A.title)
    tip:AddLine(A:L('Price cache: ','Árcache: ')..priceMarket,.6,.7,.8)
    if value then tip:AddDoubleLine(A:L('Historical offer reference (approx.)','Történeti kínálati referencia (közelítő)'),A:Money(value)..' / '..n..A:L(' days',' nap'),0.8,0.8,0.8,1,0.82,0) end
    if it.minimum then tip:AddDoubleLine(A:L('Last seen minimum','Utolsó megfigyelt minimum'),A:Money(it.minimum),0.8,0.8,0.8,1,1,1) end
    tip:AddLine(A:L('Age: ','Kor: ')..math.floor((A:Now()-(it.lastSeen or it.lastChecked))/60)..A:L(' min; ',' perc; ')..(it.available and A:TextToken(it.coverage) or A:L('no observed buyouts on last check','utolsó ellenőrzéskor nem láttunk kivásárlási ajánlatot')),0.6,0.7,0.8)
   end
   A:AddCraftCostTooltip(tip,key)
   A.inTooltip=false
  end)
  tooltip:HookScript('OnTooltipCleared',function(tip) tip.maucSignature=nil end)
 end
 end
end
