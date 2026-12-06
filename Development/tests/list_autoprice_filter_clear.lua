local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
A:ShowWindow('Market');local market=A.panels.Market
A:InsertSearchLink(link(200));market.historyKey='200';market.table.offset=4
market.clearFilter.scripts.OnClick()
ok(market.filter:GetText()=='' and not market.historyKey and market.table.offset==0,'clear resets item filter and history')
ok(not A.marketView and not A.jobs.marketView and not A.jobs.marketSort,'clear invalidates old filter jobs')
A.db.lists.test={{key='200',name='Item200',quantity=2,scope='bags',cap=0}}
local p=A.panels.Lists;p.name:SetText('test')
LIST={offer(200,2,200)};TOTAL=1
A:ShowWindow('Lists');advance(.4);A:Tick(.01)
ok(A.scan and A.procurement.listPanel==p,'opening lists automatically starts price scan')
readyPage();drain();A:RenderShoppingList(p)
ok(p.quote and p.quote.cost==200 and not p.buyAll.disabled,'automatic quote enables buying')
A:ShowWindow('Buy');A:ShowWindow('Lists');advance(.4);A:Tick(.01)
ok(A.scan,'returning to lists refreshes prices')
-- Switch while the previous list is pricing: old quote must not take over.
A.db.lists.second={{key='201',name='Item201',quantity=1,scope='bags',cap=0}}
p.name:SetText('second');A:QueueListPricing();advance(.4);A:Tick(.01)
ok(A.scan and A.scan.query.key=='201' and A.procurement.listName=='second','list switch replaces only its previous quote')
LIST={offer(201,1,150)};TOTAL=1;readyPage();drain();A:RenderShoppingList(p)
ok(p.quote and p.quote.cost==150 and p.quotedList=='second' and not p.buyAll.disabled,'new list gets its own purchase plan')
A:QueueListPricing();A:StopSearch();advance(1);A:Tick(.01)
ok(not A.scan and not A.listPriceDue,'explicit stop cancels pending automatic pricing')
return n
