local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
BAGS[0]={{id=200,count=12}};A:SnapshotBags(false)
LIST={offer(200,4,400),offer(200,4,410)};TOTAL=2
local quote
A:QuoteMaterials({{key='200',quantity=20,scope='bags'}},0,function(q) quote=q end)
readyPage();drain();ok(quote.plans[1].need==8,'only eight missing from twenty')
local paid=0;local index
PlaceAuctionBid=function(_,i) paid=paid+LIST[i].count;index=i end
ok(A:BuyMaterialQuote(quote,2000),'start valid quote')
advance(2);readyPage();drain();local q=A.procurement
A:BuyClick(A.readyBuy.row,false,q);ok(paid==4,'one stack sent')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
-- Native rows may remain unchanged until the next server event.
A:BuyClick(q.rows[q.index],false,q);ok(paid==4 and not A.trade,'stale native row cannot be bought twice')
table.remove(LIST,index);TOTAL=1;drain();advance(2);readyPage();drain()
-- Inventory rises before the final click: do not spend the stale quote.
BAGS[0]={{id=200,count=20}};A:SnapshotBags(false)
A:BuyClick(A.readyBuy.row,false,q);drain()
ok(paid==4 and not A.procurement,'stock increase prevents extra purchase')
-- Independent hard cap, including already confirmed purchases.
q={limits={['200']={target=20,base=12,bought=8,maximum=8,scope='bags'}},extra=0}
BAGS[0]={{id=200,count=12}};A:SnapshotBags(false)
ok(not A:ProcurementNeedsOffer(q,{key='200',count=1}),'in-mail confirmed quantity prevents overbuy')
q.limits['200'].bought=4
ok(not A:ProcurementNeedsOffer(q,{key='200',count=5}),'larger than remaining need blocked')
ok(A:ProcurementNeedsOffer(q,{key='200',count=4}),'remaining exact stack allowed')
return n
