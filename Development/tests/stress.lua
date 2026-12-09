local A=MortoizesAuctions
INIT(); drain(); A.ah=true; A.marketKey=A:MarketKey()
collectgarbage('collect'); local baseline=collectgarbage('count')
local first=NOW; local stats={count=10,quantity=200,minimum=1000,reference=1050}
for day=1,10 do
 NOW=first+(day-1)*86400
 for id=1,12000 do assert(A:RecordSnapshot(tostring(id),link(id),stats,'complete')) end
end
assert(A.itemCount==12000 and A.pointCount==120000,'global storage bounds')
NOW=NOW+86400
local accepted,why=A:RecordSnapshot('1',link(1),stats,'complete'); assert(not accepted and why=='point-limit')
accepted,why=A:RecordSnapshot('12001',link(12001),stats,'complete'); assert(not accepted and why=='item-limit')
collectgarbage('collect'); local saturated=collectgarbage('count')
A:ShowWindow('Market'); A:Render(); local viewTicks=drain(); assert(#A.marketView.rows==12000)
local frameCount=#FRAMES; for i=1,30 do A:Render() end; assert(#FRAMES==frameCount)
local view=A.marketView; A:Render(); assert(A.marketView==view,'cached view reused')
for i=1,10000 do assert(A:NewEntry('buy',{state='confirmed',price=i,count=1,key='1'})) end
accepted,why=A:NewEntry('buy',{}); assert(not accepted and why=='ledger-limit'); drain()
local ledgerCount=#A.db.ledger
-- Simulate reload mid-maintenance: data mutation boundaries are valid before every yield.
NOW=NOW+100*86400; A:Maintain()
local steps=0
while A.jobs.maintenance do
 local co=A.jobs.maintenance; local ok,err=coroutine.resume(co); assert(ok,err)
 if coroutine.status(co)=='dead' then A.jobs.maintenance=nil end
 steps=steps+1
 if steps%503==0 then
  local points,items=0,0
  for _,m in pairs(A.db.markets) do for _,it in pairs(m.items) do items=items+1; points=points+#it.days end end
  assert(points==A.pointCount and items==A.itemCount,'checkpoint counters')
 end
end
assert(A.itemCount==0 and A.pointCount==0 and #A.db.ledger==0,'expired dataset emptied')
local archived=0; for _,s in pairs(A.db.summaries) do archived=archived+s.count end
assert(archived==ledgerCount,'all ledger rows archived once')
A:Purge('cache'); A.marketView=nil; A.ledgerView=nil; view=nil
collectgarbage('collect'); local after=collectgarbage('count')
-- Grow a search beyond its raw-row ceiling, never the saved database.
LIST={}; for i=1,50 do LIST[i]=offer(44,1,100) end; TOTAL=10000
A:StartScan({name='Item44',key='44'})
for i=1,101 do readyPage() end
assert(A.scan and #A.scan.rows==5000,'display cap must not stop scan')
for i=102,200 do readyPage() end
assert(not A.scan and #A.results==5000 and not A.resultComplete,'search row ceiling'); drain()
assert(A.pointCount==1,'complete streamed summary seeds history despite bounded display')
assert(select(2,A:Reference('44')).auctions==10000,'all 200 pages aggregated')
-- Full market scan intentionally retains no raw offer rows.
A:StartScan({name='',full=true}); TOTAL=100; readyPage(); readyPage(); drain()
assert(#A.results==5000 and not A.resultComplete,'full scan preserves bounded prior search, adds no raw archive')
assert(select(2,A:Reference('44')).auctions==100,'summary includes both identical pages')
-- Bound the planner even under adversarial combinations.
local rows={}; for i=1,5000 do local r=offer(44,1+(i%19),100000-i); r.key='44'; rows[i]=r end
local result,err; A:PlanPurchase(rows,'44',2000,200,0,0,function(p,e) result,err=p,e end); local planTicks=drain()
assert(not result and err,'planner exits at work/node limit')
assert(planTicks<15000,'bounded planning resumes')
return {checks=20,baseline_kib=baseline,saturated_history_kib=saturated,after_expiry_kib=after,history_delta_kib=saturated-baseline,market_view_resumes=viewTicks,maintenance_resumes=steps,planner_resumes=planTicks}
