local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
LIST={offer(200,2,200),offer(201,1,100),offer(202,1,110)};TOTAL=3
local rows={A:ReadRow('list',1),A:ReadRow('list',2),A:ReadRow('list',3)}
local purchased=0
local q={rows=rows,index=0,spent=0,budget=1000,buying=true,onPurchase=function(e) purchased=purchased+e.count end}
A.procurement=q
-- First offer was sold before validation. Continue without an API purchase.
table.remove(LIST,1);TOTAL=2
A:ProcurementNext();advance(2);readyPage();drain()
ok(A.procurement==q and q.index==2 and q.skipped==1,'missing offer advances queue')
ok(not CALLS.buy and purchased==0 and q.spent==0,'skipped is not purchased')
advance(2);readyPage();drain();ok(A.readyBuy and A.readyBuy.row.key=='201','next item prepared')
-- Second offer disappears between validation and the actual bid.
A:BuyClick(A.readyBuy.row,false,q)
ERR_ITEM_NOT_FOUND='Item not found.'
A:TradingEvent('UI_ERROR_MESSAGE',ERR_ITEM_NOT_FOUND);drain()
ok(A.procurement==q and q.index==3 and q.skipped==2,'explicit rejection advances')
ok(purchased==0 and q.spent==0,'rejected offer not counted')
advance(2);readyPage();drain();ok(A.readyBuy and A.readyBuy.row.key=='202','third offer prepared')
A:BuyClick(A.readyBuy.row,false,q)
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
ok(not A.procurement and purchased==1 and q.spent==110,'only confirmed third offer counted')
ok(A.status:find('2',1,true),'final status reports skipped count')
-- A scan timeout is not proof of an unavailable offer.
q={rows=rows,index=0,spent=0,budget=1000,buying=true};A.procurement=q;A:ProcurementNext();A:StopScan('timeout');drain()
ok(A.procurement==q and q.skipped==1 and q.index==2,'pre-bid validation timeout skips safely');A:StopProcurement('cancelled');drain()
-- A missing receipt cannot authorize another purchase.
q={rows={rows[3],rows[2]},index=0,spent=0,budget=1000,buying=true};A.procurement=q;A:ProcurementNext();advance(2);drain();readyPage();drain()
A:BuyClick(A.readyBuy.row,false,q);advance(21);A:TradeTick();drain()
ok(not A.procurement and q.index==1 and not q.skipped,'uncertain purchase stops queue')
-- Stop also cancels a scheduled skip, before the next query.
q={rows=rows,index=1,spent=0,budget=1000,buying=true};A.procurement=q
A:SkipProcurementOffer(q,'offer-missing');A:StopProcurement('cancelled');drain()
ok(not A.procurement and not A.scan and q.index==1,'stop cancels continuation')
return n
