local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
BAGS[0]={{id=200,count=1},{id=201,count=1}};A:SnapshotBags(false)
A:ShowWindow('Sell');A:SelectSellItem({key='200',bag=0,slot=1})
local old=A.scan;ok(old and old.query.sell,'sell scan tagged')
A:SelectSellItem({key='201',bag=0,slot=2})
ok(A.sell.key=='201' and A.scan.query.key=='201','switch restarts for new item')
ok(old.callback==nil,'old callback cancelled')
local stale=A.scan.callback
A:SelectSellItem({key='200',bag=0,slot=1})
stale({rows={offer(201,1,900)},missing=0},'complete')
ok(not A.panels.Sell.competitionComplete,'late old-item callback ignored')
A:StopSearch();drain()
A:ShowWindow('Market');local p=A.panels.Market
ok(A:InsertSearchLink(link(200)),'market accepts shift-click item')
ok(p.filter:GetText()=='Item200','market filter uses item name')
local function record(price,total)
 local stats={count=1,quantity=2,total=total,minimum=price,reference=price};A:RecordSnapshot('200',link(200),stats,'complete');A:Changed()
end
record(100,300);record(80,200)
local _,item=A:Reference('200')
ok(A:MarketRatio(item,'minimum')==80,'current minimum vs prior minimum')
local ratio=A:MarketRatio(item,'average');ok(math.abs(ratio-80/150*100)<.001,'prior quantity-weighted mean')
p.basis:SetValue('minimum');p.percent:SetText('90');A:Render();drain();A:Render();drain();A:Render()
ok(#A.marketView.rows==1,'below ninety included')
p.percent:SetText('80');A:Render();drain();A:Render();drain();A:Render()
ok(#A.marketView.rows==0,'strict less-than excludes equality')
p.autoRefresh:SetChecked(true);p.autoRefresh.scripts.OnClick();A:Tick(.01)
ok(A.scan and A.scan.query.marketWatch and A.scan.query.name=='Item200','periodic scan follows text filter')
A:ShowWindow('Sell');ok(not A.scan and not p.autoRefresh:GetChecked(),'leaving market releases query immediately')
return n
