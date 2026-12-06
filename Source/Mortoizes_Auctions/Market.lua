local A=MortoizesAuctions
function A:MarketRatio(item,basis)
 if not item.available or not item.previousAt or self:Now()-item.previousAt>self.db.settings.days*86400 then return end
 local reference=basis=='minimum' and item.previousMinimum or item.previousAverage
 if reference and reference>0 and item.minimum then return item.minimum/reference*100,reference end
end
function A:MarketWatchActive()
 local p=self.panels and self.panels.Market
 return self.ah and self.view=='Market' and self.window and self.window:IsShown() and p and p.autoRefresh and p.autoRefresh:GetChecked()
end
function A:MarketWatchTick()
 if not self:MarketWatchActive() then
  if self.scan and self.scan.query.marketWatch then self.scan.callback=nil;self:StopScan('cancelled') end
  return
 end
 if self:ListBusy() or (self.marketWatchDue and GetTime()<self.marketWatchDue) then return end
 self.marketWatchDue=GetTime()+60
 local name=self.panels.Market.filter:GetText()
 self:StartScan({name=name,full=true,marketWatch=true},function() A.marketWatchDue=GetTime()+60;A:Dirty() end)
end
function A:Rule(key)
 local r=self:Copy(self.db.settings)
 local base=tostring(key):match('^%d+')
 local winner
 for name,g in pairs(self.db.groups) do
  if g.items and (g.items[key] or g.items[base]) and (not winner or (g.priority or 0)>(winner.priority or 0) or ((g.priority or 0)==(winner.priority or 0) and name<winner.name)) then winner={name=name,priority=g.priority,rule=g.rule} end
 end
 if winner then for k,v in pairs(winner.rule or {}) do r[k]=v end end
 for k,v in pairs(self.db.rules[base] or {}) do r[k]=v end
 for k,v in pairs(self.db.rules[key] or {}) do r[k]=v end
 return r,winner and winner.name
end
function A:SaveRule(key,r)
 if not key then return false end
 if not self.db.rules[key] and self:Count(self.db.rules)>=self.limits.rules then return false end
 local out={}
 for _,k in ipairs({'minimum','normal','maximum','undercut'}) do out[k]=self:Integer(r[k],0,2000000000); if not out[k] then return false end end
 out.stack=self:Integer(r.stack,1,1000); out.keep=self:Integer(r.keep,0,100000); out.duration=self:Integer(r.duration,1,3)
 if not out.stack or not out.keep or not out.duration or (out.maximum>0 and out.minimum>out.maximum) then return false end
 out.percent=r.percent==true; if out.percent and out.undercut>100 then return false end
 out.below=r.below=='normal' and 'normal' or 'skip'; out.absent=r.absent=='reference' and 'reference' or 'normal'
 self.db.rules[key]=out; return true
end
function A:CompetitorSummary(key,rows)
 local out={offers=0,quantity=0,total=0}
 for _,row in ipairs(rows or {}) do
  if row.key==key and row.buyout>0 and row.count>0 and row.owner~='' and row.owner~=UnitName('player') and not self.db.characters[GetRealmName()..'/'..row.owner] then
   local unit=row.buyout/row.count
   out.minimum=math.min(out.minimum or unit,unit); out.maximum=math.max(out.maximum or unit,unit)
   out.offers=out.offers+1; out.quantity=out.quantity+row.count; out.total=out.total+row.buyout
  end
 end
 if out.quantity>0 then out.average=out.total/out.quantity end
 return out
end
function A:Recommend(key,rows,basis,subtract)
 local rule=self:Rule(key); local lowest
 for _,row in ipairs(rows or {}) do if row.key==key and row.buyout>0 and row.owner~='' and row.owner~=UnitName('player') then
  local own=self.db.characters[GetRealmName()..'/'..row.owner]
  if not own then local p=row.buyout/row.count; if not lowest or p<lowest then lowest=p end end
 end end
 local p,why
 if lowest then
  lowest=basis or lowest
  p=subtract==false and math.floor(lowest) or (rule.percent and math.floor(lowest*(1-rule.undercut/100)) or math.floor(lowest-rule.undercut))
  why=self:L('Fresh competitor minus undercut','Friss konkurens ár mínusz alávágás')
  if p<rule.minimum then
   if rule.below=='skip' then return nil,self:L('Competitor below your minimum','A konkurens a minimumod alatt van') end
   p=rule.normal; why=self:L('Below minimum: normal price','Minimum alatt: normálár')
  end
 else
  p=rule.absent=='reference' and self:Reference(key) or rule.normal
  why=self:L('No known competitor: configured fallback','Nincs ismert konkurens: beállított tartalékár')
 end
 if not p or p<=0 then return nil,self:L('No usable price; enter one manually','Nincs használható ár; adj meg kézi árat') end
 p=math.max(rule.minimum,math.floor(p)); if rule.maximum>0 then p=math.min(p,rule.maximum) end
 return p,why
end
function A:StatsNew() return {count=0,quantity=0,total=0,minimum=nil,bins={},binCount=0,binStep=1} end
function A:StatsAdd(s,row)
 if row.buyout<=0 or row.count<=0 then return end
 local unit=row.buyout/row.count
 s.count=s.count+1; s.quantity=s.quantity+row.count; s.total=s.total+row.buyout; s.minimum=math.min(s.minimum or unit,unit)
 -- Bounded log-price histogram; approximate median clearly identified in UI/help.
 local raw=math.log(math.max(1,unit))/math.log(1.08)
 local bin=math.floor(raw/(s.binStep or 1))
 local added=not s.bins[bin]
 s.bins[bin]=(s.bins[bin] or 0)+1
 if added then s.binCount=s.binCount+1 end
 while s.binCount>32 do
  local bins={}; for k,n in pairs(s.bins) do local b=math.floor(k/2); bins[b]=(bins[b] or 0)+n end
  s.bins=bins; s.binCount=self:Count(bins); s.binStep=(s.binStep or 1)*2
 end
 return added
end
function A:StatsFinish(s)
 if s.count==0 then return s end
 local keys={}; for k in pairs(s.bins) do keys[#keys+1]=k end; table.sort(keys)
 local count=0
 for _,k in ipairs(keys) do count=count+s.bins[k]; if count>=s.count/2 then s.reference=math.floor(1.08^((k+0.5)*(s.binStep or 1))); break end end
 s.bins=nil; return s
end
function A:SortRows(rows,field,descending,done,jobKey,progress,reverseOrder)
 self:Job(jobKey or 'sort',function()
  local src,dst,keys={},{},{}
  local n=#rows
  local passes=0;local span=1
  while span<n do passes=passes+1;span=span*2 end
  local total=math.max(1,n*(reverseOrder and 2 or 1+passes))
  local elapsedMS=debugprofilestop
  local started=elapsedMS and elapsedMS() or 0
  local previous=0
  local function checkpoint(work)
   if work-previous>=4096 or (elapsedMS and elapsedMS()-started>=A.db.settings.budget*.75) then
    if progress then progress(work/total) end
    A:Yield()
    previous=work;started=elapsedMS and elapsedMS() or 0
   end
  end
  local function before(a,b)
   local av,bv=keys[a],keys[b]
   if av==nil then return bv==nil end
   if bv==nil then return true end
   if descending then return av>=bv end
   return av<=bv
  end
  local ordered=true
  for i=1,n do
   local row=rows[i];src[i]=row
   if field=='unit' then keys[row]=row.buyout>0 and row.buyout/row.count or nil
   elseif field=='buyout' then keys[row]=row.buyout>0 and row.buyout or nil
   else keys[row]=row[field] end
   if ordered and i>1 and not before(src[i-1],row) then ordered=false end
   if i%128==0 then checkpoint(i) end
  end
  if reverseOrder and not ordered then
   -- Reverse groups, keeping ties stable and keeping unpriced rows at the end.
   local out,last=1,n
   while last>0 and keys[src[last]]==nil do last=last-1 end
   local priced=last
   while last>0 do
    local first=last
    while first>1 and keys[src[first-1]]==keys[src[last]] do first=first-1 end
    for i=first,last do
     dst[out]=src[i];if out%128==0 then checkpoint(n+out) end;out=out+1
    end
    last=first-1
   end
   for i=priced+1,n do dst[i]=src[i];if i%128==0 then checkpoint(n+i) end end
   done(dst);return
  end
  local width=1;local work=n
  while not ordered and width<n do
   for left=1,n,width*2 do
    local mid=math.min(left+width,n+1);local right=math.min(left+2*width,n+1);local i,j=left,mid
    for k=left,right-1 do
     if i<mid and (j>=right or before(src[i],src[j])) then dst[k]=src[i];i=i+1
     else dst[k]=src[j];j=j+1 end
     if k%128==0 then checkpoint(work+k) end
    end
   end
   src,dst=dst,src;width=width*2;work=work+n
  end
  done(src)
 end)
end
function A:PlanPurchase(rows,key,quantity,extra,maxUnit,budget,done)
 quantity=self:Integer(quantity,1,2000); extra=self:Integer(extra or 0,0,200)
 if not quantity or not extra then return nil,'quantity-limit' end
 self:Job('planner',function()
  local maxQ=quantity+extra;local considered,nodes,work,effort=0,0,0,0
  local clock=debugprofilestop or function() return GetTime()*1000 end
  local sliceAt,sliceWork=clock(),0
  local function checkpoint()
   effort=effort+1
   if effort%128==0 and (effort-sliceWork>=4096 or clock()-sliceAt>=math.max(.2,A.db.settings.budget*.6)) then
    A:Yield();sliceAt=clock();sliceWork=effort
   end
  end
  -- A feasible plan can use at most floor(maxQ/count) stacks of one size.
  -- Retain those cheapest occurrences in bounded heaps, keeping original ties.
  local groups,keep={},{}
  local function worse(a,b) return a.row.buyout>b.row.buyout or (a.row.buyout==b.row.buyout and a.index>b.index) end
  for index,row in ipairs(rows) do
   if row.key==key and row.count>0 and row.buyout>0 and row.owner~='' and not A.db.characters[GetRealmName()..'/'..row.owner] and row.owner~=UnitName('player') and (not maxUnit or maxUnit==0 or row.buyout/row.count<=maxUnit) then
    considered=considered+1
    local limit=math.floor(maxQ/row.count)
    if limit>0 and (not budget or budget==0 or row.buyout<=budget) then
     local heap=groups[row.count];if not heap then heap={};groups[row.count]=heap end
     local item={row=row,index=index}
     if #heap<limit then
      local i=#heap+1;heap[i]=item
      while i>1 do local parent=math.floor(i/2);if not worse(heap[i],heap[parent]) then break end;heap[i],heap[parent]=heap[parent],heap[i];i=parent;checkpoint() end
     elseif worse(heap[1],item) then
      heap[1]=item;local i=1
      while i*2<=#heap do
       local child=i*2;if child<#heap and worse(heap[child+1],heap[child]) then child=child+1 end
       if not worse(heap[child],heap[i]) then break end
       heap[i],heap[child]=heap[child],heap[i];i=child;checkpoint()
      end
     end
    end
   end
   checkpoint()
  end
  local retained=0
  for _,heap in pairs(groups) do for _,item in ipairs(heap) do keep[item.index]=true;retained=retained+1;checkpoint() end end
  groups=nil
  local dp={[0]={cost=0}}
  for index,row in ipairs(rows) do
   if keep[index] then
    for q=maxQ-row.count,0,-1 do
     local prev=dp[q];local nq=q+row.count
     if prev then
      local cost=prev.cost+row.buyout
      if (not budget or budget==0 or cost<=budget) and (not dp[nq] or cost<dp[nq].cost) then dp[nq]={cost=cost,row=row,prev=prev};nodes=nodes+1 end
     end
     work=work+1
     if nodes>50000 or work>1000000 then done(nil,A:L('Planning limit reached. Narrow the search or quantity.','Tervezési korlát elérve. Szűkítsd a keresést vagy a mennyiséget.'),'planning-limit');return end
     checkpoint()
    end
   end
   checkpoint()
  end
  local best,bq
  for q=quantity,maxQ do if dp[q] and (not best or dp[q].cost<best.cost) then best,bq=dp[q],q end;checkpoint() end
  if not best then done(nil,A:L('No combination meets quantity and price limits.','Nincs a mennyiségi és árkorlátoknak megfelelő kombináció.'),'unavailable');return end
  local result={cost=best.cost,quantity=bq,rows={},at=A:Now(),considered=considered,retained=retained}
  while best.row do result.rows[#result.rows+1]=best.row;best=best.prev;checkpoint() end
  done(result)
 end)
 return true
end
