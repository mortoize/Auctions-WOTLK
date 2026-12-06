local A=MortoizesAuctions
-- One native getAll request. Stream summaries; never retain the raw auction list in SavedVariables.
function A:FastScanTick(s,now)
 if s.phase=='query' then
  local can,all=CanSendAuctionQuery()
  if not all then self:StopScan('unavailable'); self:Notify(self:L('Fast scan unavailable. Use paged scan.','Gyors scan nem elérhető. Használd a lapozott scant.')); return end
  if not can then
   s.gateAt=s.gateAt or now
   if now-s.gateAt>20 then self:StopScan('timeout') end
   return
  end
  s.phase='waiting'; s.sentAt=now; self.sendingQuery=true
  self:InvalidateOfferPage()
  QueryAuctionItems('',nil,nil,nil,nil,nil,0,false,nil,true)
  self.sendingQuery=false; self:Trace('getall','sent'); self.status=self:L('Fast scan: receiving full market…','Gyors scan: teljes piac fogadása…'); self:Dirty(); return
 end
 -- GetAll consumes its cooldown immediately: never require canQueryAll again, never auto-resend.
 if now-s.sentAt>(s.readStarted and 1800 or 90) then self:StopScan('timeout'); return end
 local batch,total=GetNumAuctionItems('list'); batch=batch or 0; total=total or 0
 if s.phase=='waiting' then
  if not s.eventAt or batch~=total then return end
  if s.batch~=batch then s.batch=batch; s.stableAt=now; return end
  if now-math.max(s.eventAt,s.stableAt or now)<.5 then return end
  s.phase='fast-read'; s.cursor=1; s.processed=0; s.missing=0; s.total=total; s.pages=1
  s.stats={}; s.itemCount=0; s.binCount=0; s.readEvent=s.eventAt; s.readStarted=s.readStarted or now; s.nextRead=now
  self:Trace('getall-read','batch='..batch)
 end
 if s.phase~='fast-read' then return end
 -- Cache completion can change the native list during processing. Restart aggregation, not the server query.
 if batch~=s.batch or total~=s.total then
  s.passes=(s.passes or 0)+1
  if s.passes>3 then s.missing=math.max(1,s.missing); self:StopScan('unstable'); return end
  s.phase='waiting'; s.stableAt=now; return
 end
 -- A frame budget alone scales with FPS and can flood item/name-cache requests.
 -- At most 25 native rows per 100 ms, no catch-up burst after a stalled frame.
 if now<(s.nextRead or 0) then return end
 s.nextRead=now+.1
 local started=debugprofilestop and debugprofilestop() or 0
 for i=s.cursor,math.min(batch,s.cursor+24) do
  local link=GetAuctionItemLink('list',i); local key=self:Key(link)
  local _,_,count,_,_,_,_,_,buyout=GetAuctionItemInfo('list',i)
  if not key or not count or count<=0 or buyout==nil then s.missing=s.missing+1
  elseif buyout>0 then
   local st=s.stats[key]
   if not st then
    if s.itemCount<self.limits.items then
     st=self:StatsNew(); st.link=link; s.stats[key]=st; s.itemCount=s.itemCount+1
    else s.summarySkipped=(s.summarySkipped or 0)+1 end
   end
   if st then self:StatsAdd(st,{buyout=buyout,count=count}) end
  end
  s.cursor=i+1; s.processed=i
  if debugprofilestop and debugprofilestop()-started>=self.db.settings.budget then break end
 end
 self.status=string.format(self:L('Fast scan: %d / %d offers processed','Gyors scan: %d / %d ajánlat feldolgozva'),s.processed,batch); self:Dirty()
 if s.cursor>batch then
  if s.missing>0 and (s.passes or 0)<3 then
   s.passes=(s.passes or 0)+1; s.phase='waiting'; s.stableAt=now+1; return
  end
  self:StopScan('complete')
 end
end
