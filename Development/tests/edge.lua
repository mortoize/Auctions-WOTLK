local A=MortoizesAuctions
INIT(); drain(); A.ah=true; A.marketKey=A:MarketKey()
local checks=0
local function ok(x,msg) assert(x,msg); checks=checks+1 end
-- Delayed/missing item information must remain partial.
LIST={offer(1,1,100)}; LIST[1].link=nil; TOTAL=1
A:StartScan({name='Item1',key='1'}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); advance(6); A:ScanTick(); advance(.2); A:ScanTick(); drain()
ok(not A.resultComplete,'missing info not complete'); ok(A.pointCount==0,'missing info no history')
A:StartScan({name='x',minLevel=-1}); ok(not A.scan,'invalid filter rejected')
A:StartScan({name=string.rep('x',64)}); ok(not A.scan,'oversized name rejected')
CANQUERY=false; A:StartScan({name='x'}); A:ScanTick(); advance(21); A:ScanTick(); drain(); ok(not A.scan,'query gate times out'); CANQUERY=true
-- Queue list refreshes without dropping the previous commit job.
A.db.lists.Batch={{key='1',link=link(1)},{key='2',link=link(2)}}
LIST={offer(1,1,100)}; A:RefreshList('Batch'); readyPage(); drain(); ok(A.scan and A.scan.query.key=='2','second list query starts after commit')
LIST={offer(2,1,200)}; readyPage(); drain(); ok(A:Reference('1') and A:Reference('2'),'both list summaries committed'); ok(not A.listRefresh,'list queue ends')
-- Unknown confirmation, missing owner and insufficient funds never spend.
LIST={offer(3,1,300,'')}; A:StartScan({name='Item3'}); readyPage(); drain(); A:PrepareBuy(A.results[1],false,false); readyPage(); drain(); ok(not A.readyBuy,'unknown owner prevents buy')
LIST={offer(3,1,300)}; A:StartScan({name='Item3'}); readyPage(); drain(); A:PrepareBuy(A.results[1],false,false); readyPage(); drain(); MONEY=0; A:ExecuteBuy(); ok(not CALLS.buy,'no money no buy'); MONEY=1000000
-- Confirmation after AH closure must be inert.
A:PrepareBuy(A.results[1],false,false); readyPage(); drain(); A:Event('AUCTION_HOUSE_CLOSED'); A:ExecuteBuy(); ok(not CALLS.buy,'closed AH no buy'); drain(); A.ah=true
-- An invoice matching multiple existing buys cannot double count the money.
for i=1,2 do A:NewEntry('buy',{key='4',link=link(4),count=1,price=400,state='confirmed'}) end
A.mailOpen=true; INBOX={{typ='buyer',id=4,count=1,bid=400}}; A:ReadMail(); drain()
ok(A.db.ledger[#A.db.ledger].state=='uncertain','ambiguous invoice explicit')
local total=0; for _,r in ipairs(A.db.ledger) do if r.state=='confirmed' and r.kind=='buy' then total=total+r.price end end; ok(total==800,'ambiguous invoice not double counted')
-- Pending timeout reconciles when a unique buyer invoice arrives.
local uncertain=A:NewEntry('buy',{key='5',link=link(5),count=1,price=500,state='uncertain'})
INBOX={{typ='buyer',id=5,count=1,bid=500}}; A:ReadMail(); drain(); ok(uncertain.state=='confirmed' and uncertain.invoiced,'late invoice resolves timeout')
local stored=A.db; local settings=stored.settings; A:InitStorage(); ok(A.db==stored and A.db.settings==settings,'reload preserves data')
local count=#A.db.ledger; A:ReadMail(); drain(); ok(#A.db.ledger==count,'reload preserves invoice identities')
local foreign=A:NewEntry('buy',{price=600}); A.trade={kind='buy',entry=foreign,started=GetTime()}; PlaceAuctionBid('list',1,600); ok(not A.trade and foreign.state=='uncertain','foreign trade cannot confirm ours')
-- Unknown schemas are preserved and explicitly refused.
MortoizesAuctionsDB={schema=999,valuable='keep'}; local success=pcall(function() A:InitStorage() end); ok(not success and MortoizesAuctionsDB.valuable=='keep','future schema preserved'); MortoizesAuctionsDB=stored
-- Manual deletion never destroys lists/rules or permits invoice replay.
A.db.rules['6']={normal=600}; local marks=A:Count(A.db.mailMarks); A:Purge('ledger'); ok(A:Count(A.db.mailMarks)==marks and A.db.rules['6'] and A.db.lists.Batch,'purge isolation')
-- Concurrent growth must not invalidate a yielding hash-table traversal.
A:Maintain()
A:Job('commit',function() for id=1,1000 do A:RecordSnapshot(tostring(10000+id),link(10000+id),{count=1,quantity=1,minimum=1,reference=1},'complete'); A:Yield() end; A:Changed() end)
A:ShowWindow('Market'); A:Render(); drain(); A:Render(); drain()
ok(A.itemCount>=1000,'writer and cleanup coexist'); ok(A.marketView and #A.marketView.rows>=1000,'view publishes a stable revision')
-- Day detail renders actual retained observations without new frames.
A.panels.Market.historyKey='10001'; A:Render(); ok(A.panels.Market.table.count==1,'daily history detail')
return checks
