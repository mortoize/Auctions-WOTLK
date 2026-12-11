local A=MortoizesAuctions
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
   local matched,candidates=nil,0
   for i,r in ipairs(self.db.ledger) do
    if r.character==self:Character() and not r.invoiced and (r.state=='confirmed' or r.state=='uncertain' or r.state=='partial') then
     if g.typ=='buyer' and (r.kind=='buy' or r.kind=='bid') and r.price==g.bid and (not g.key or r.key==g.key) and (not g.count or r.count==g.count) and GetItemInfo(r.link)==g.name then matched=r; candidates=candidates+1
     elseif g.typ=='seller' and r.kind=='post' and (r.price==0 or r.price>=g.bid) and (r.minBid or 0)<=g.bid and GetItemInfo(r.link)==g.name and (r.posted or 0)>(r.sold or 0) then matched=r; candidates=candidates+1 end
    end
    if i%128==0 then self:Yield() end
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
