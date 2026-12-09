local A=MortoizesAuctions
local checks=0
local function eq(a,b,label) assert(a==b,(label or '')..': expected '..tostring(b)..', got '..tostring(a)); checks=checks+1 end
local function ok(a,label) assert(a,label or 'assertion failed'); checks=checks+1 end
INIT(); drain()
eq(A.db.schema,1,'fresh schema'); ok(ElvUI[1].Options.args.mortoizesAuctions,'native options'); ok(PLUGIN,'plugin integration')
eq(A:Key(link(1)),'1'); eq(A:Key('item:1:2:0:0:0:0:-7:123:80'),'1:2:0:0:0:0:-7:123'); eq(A:Key('item:1:2:0:0:0:0:-7:123:1'),'1:2:0:0:0:0:-7:123')
eq(A:ParseMoney('1,2345'),12345); eq(A:ParseMoney('-1'),nil); eq(A:ParseMoney('nan'),nil)
eq(A:MarketKey(),'WarmaneTest/Horde'); RATE=.25; eq(A:MarketKey(),'WarmaneTest/Neutral'); RATE=.05
local st={count=2,quantity=40,minimum=100,reference=120}
A:RecordSnapshot('1',link(1),st,'partial'); eq(A.pointCount,0,'partial never history')
A:RecordSnapshot('1',link(1),st,'complete'); eq(A.pointCount,1)
A:RecordSnapshot('1',link(1),{count=1,quantity=20,minimum=90,reference=110},'complete'); eq(A.pointCount,1,'one point per day'); eq(A:Reference('1'),110)
NOW=NOW+86400; A:RecordSnapshot('1',link(1),st,'complete'); eq(A:Reference('1'),115,'daily median')
local limits=A:Copy(A.limits); A.limits.items=A.itemCount
local accepted,why=A:RecordSnapshot('2',link(2),st,'complete'); eq(accepted,nil); eq(why,'item-limit'); A.limits=limits
local r={minimum=100,normal=200,maximum=300,undercut=1,keep=2,stack=20,duration=2}
ok(A:SaveRule('1',r)); r.percent=true; r.undercut=101; eq(A:SaveRule('1',r),false,'invalid percentage')
local row=A:Copy(offer(1,20,4000)); row.key='1'
eq(A:Recommend('1',{row}),199); row.owner='Mortoize'; eq(A:Recommend('1',{row}),200,'own excluded')
row.owner='Trader'; row.buyout=1000; eq(A:Recommend('1',{row}),nil,'minimum skip')
A.db.groups.Materials={items={['2']=true},rule={normal=555},priority=5}; eq(A:Rule('2').normal,555)
A:SaveRule('2',{minimum=0,normal=666,maximum=0,undercut=1,keep=0,stack=20,duration=2}); eq(A:Rule('2').normal,666,'item overrides group')
local rows={}; for _,v in ipairs({{6,600},{4,350},{10,1200}}) do local t=offer(1,v[1],v[2]); t.key='1'; rows[#rows+1]=t end
local plan; A:PlanPurchase(rows,'1',10,0,0,0,function(p) plan=p end); drain(); eq(plan.cost,950,'optimal full stacks'); eq(plan.quantity,10); eq(#plan.rows,2)
local fail; A:PlanPurchase(rows,'1',10,0,0,900,function(p,e) fail=not p and e end); drain(); ok(fail,'budget prevents plan')
local sorted; A:SortRows(rows,'unit',false,function(s) sorted=s end); drain(); eq(sorted[1].buyout,350)
A.ah=true; A.marketKey=A:MarketKey(); LIST={offer(3,5,500)}; TOTAL=1
A:StartScan({name='Item3',key='3'}); readyPage(); eq(A.scan,nil,'completed response'); drain(); eq(#A.results,1); eq(A.resultComplete,true); ok(A:Reference('3'),'complete history')
local history=A.pointCount; LIST={offer(4,5,600)}; A:StartScan({name='Item4',key='4',minLevel=1}); readyPage(); drain(); eq(A.pointCount,history,'filtered scan no history')
LIST={offer(4,5,600)}; A:StartScan({name='Item4'}); A:ScanTick(); QueryAuctionItems('foreign'); eq(A.scan,nil,'foreign query cancels'); drain(); eq(A.resultComplete,false)
LIST={offer(5,1,500)}; TOTAL=100; A:StartScan({name='Item5'}); readyPage(); ok(A.scan,'page 2 pending'); A:StopScan('paused'); drain(); ok(A.paused); A:ResumeScan(); eq(A.scan.page,0,'resume starts fresh'); A:StopScan('cancelled'); drain()
LIST={offer(6,1,600)}; TOTAL=1; A:StartScan({name='Item6'}); A:ScanTick(); for i=1,3 do advance(13); A:ScanTick(); A:ScanTick() end; eq(A.scan,nil,'timeout bounded'); drain()
-- Identical rows on successive pages keep true multiplicity.
LIST={}; for i=1,50 do LIST[i]=offer(7,1,700) end; TOTAL=100
A:StartScan({name='Item7',key='7'}); readyPage(); readyPage(); drain(); eq(#A.results,100,'identical auction multiplicity'); eq(select(2,A:Reference('7')).auctions,100)
LIST={offer(8,2,800)}; TOTAL=1; A:StartScan({name='Item8',key='8'}); readyPage(); drain()
local target=A.results[1]; A.plan={rows={target},cost=800,quantity=2}; A:PrepareBuy(target,false,false); readyPage(); drain(); ok(A.readyBuy,'live revalidated offer'); ok(A.plan,'plan survives validation')
LIST[1].buyout=900; A:ExecuteBuy(); eq(CALLS.buy,nil,'changed offer never purchased')
LIST[1].buyout=800; A:PrepareBuy(target,false,false); readyPage(); drain(); A:ExecuteBuy(); eq(CALLS.buy[3],800); A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED); eq(A.trade,nil); eq(#A.plan.rows,0,'plan consumes confirmed stack')
local bought=A.db.ledger[#A.db.ledger]; eq(bought.state,'confirmed')
A:PrepareBuy(target,false,false); drain(); readyPage(); drain(); advance(21); A:ExecuteBuy(); eq(#A.db.ledger,1,'expired confirm no transaction')
BAGS[0]={{id=9,count=20}}; A:SnapshotBags(false); A:LoadSell(0,1); ok(A.sell); A:PreparePost(10,2,1000,1200,2); ok(A.trade,'post starts immediately'); eq(CALLS.post[4],10); eq(CALLS.post[5],2)
A:TradingEvent('AUCTION_MULTISELL_UPDATE',1,2); ok(A.trade); A:TradingEvent('AUCTION_MULTISELL_FAILURE'); eq(A.db.ledger[#A.db.ledger].state,'partial'); eq(A.db.ledger[#A.db.ledger].posted,1)
eq(A.sell,nil,'partial multisell clears the completed posting form'); A:LoadSell(0,1)
local request={sell=A:Copy(A.sell),stack=10,stacks=2,bid=1000,buyout=1200,duration=2}; BAGS[0][1].count=1; A:ExecutePost(request); eq(A.trade,nil,'stock revalidated at final click'); BAGS[0][1].count=20
A:LoadSell(0,1); ClickAuctionSellItemButton(); eq(A.sell,nil,'foreign sell slot invalidated')
OWNER={offer(10,2,1000)}; local owned=A:ReadRow('owner',1); A:PrepareCancel(owned); eq(CALLS.cancel,1); A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_REMOVED); eq(A.trade,nil)
-- Buyer invoices enrich an existing buy; collecting attachments does not duplicate it.
A.mailOpen=true; INBOX={{typ='buyer',id=8,count=2,bid=800}}; local n=#A.db.ledger; A:ReadMail(); drain(); eq(#A.db.ledger,n); ok(bought.invoiced)
INBOX[1].count=nil; A:ReadMail(); drain(); eq(#A.db.ledger,n,'collected attachment invariant')
INBOX={{typ='seller',id=11,bid=1000,fee=50,money=950}}; A:ReadMail(); drain(); eq(#A.db.ledger,n+1); eq(A.db.ledger[#A.db.ledger].kind,'sale')
INBOX[1].money=0; A:ReadMail(); drain(); eq(#A.db.ledger,n+1,'collected money invariant')
INBOX[2]=A:Copy(INBOX[1]); A:ReadMail(); drain(); eq(#A.db.ledger,n+2,'invoice multiplicity')
-- Pending operations are never blindly resent.
local pending=A:NewEntry('buy',{price=100}); A.trade={kind='buy',entry=pending,started=GetTime()}; advance(21); A:TradeTick(); eq(pending.state,'uncertain')
local before=#A.db.ledger; NOW=NOW+100*86400; A:Maintain(); drain(); eq(#A.db.ledger,0,'aged ledger compacted'); ok(A:Count(A.db.summaries)>0,'monthly archive'); eq(A.itemCount,0,'inactive prices expire'); eq(A.pointCount,0)
local summaryCount=0; for _,s in pairs(A.db.summaries) do summaryCount=summaryCount+s.count end; eq(summaryCount,before,'exactly once archiving')
A:Maintain(); drain(); local c=0; for _,s in pairs(A.db.summaries) do c=c+s.count end; eq(c,before,'archive idempotent')
ok(A:SaveList('Materials',{{key='1',quantity=20,cap=100,scope='bags'}})); eq(#A.db.lists.Materials,1)
for _,v in ipairs({'Buy','Sell','Owned','Market','Ledger','Lists','Data','Help'}) do A:ShowWindow(v); A:Render(); drain(); A:Render() end
eq(#A.panels.Buy.table.rows,11,'pooled rows'); ok(ElvUI[1].Options.args.mortoizesAuctions.args.help.args.start,'EC help');ok(A:HelpText():find('MORTOIZE'),'HU help'); MortoizeLocale_Mortoizes_Auctions='enUS'; ok(A:HelpText():find('USER GUIDE'),'EN help')
local frameCount=#FRAMES; for i=1,10 do A:ShowWindow('Buy'); A:Render() end; eq(#FRAMES,frameCount,'no frame churn')
COMBAT=true; A:ShowWindow(); ok(A.wantWindow); COMBAT=false; A:Event('PLAYER_REGEN_ENABLED'); eq(A.wantWindow,nil)
A.window:Hide(); A.dirty=false; A:Tick(.1); eq(A.driver:IsShown(),false,'idle driver sleeps')
return checks
