local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local hardware=false;local sent=0;local purchasedIndex
PlaceAuctionBid=function(_,index) purchasedIndex=index;assert(hardware,'purchase escaped click context');sent=sent+1 end
LIST={offer(200,2,200),offer(200,2,210)};TOTAL=2
local quote
A:QuoteMaterials({{key='200',quantity=4,scope='bags',cap=0}},0,function(q) quote=q end)
readyPage();drain();ok(quote and quote.cost==410,'two-stack quote')
local p=A.panels.Lists
A.db.lists.test={{key='200',quantity=4,scope='bags',cap=0}}
p.name:SetText('test')
ok(A:BuyMaterialQuote(quote,1000),'queue started')
A.procurement.panel=p;A.procurement.listName='test'
readyPage();drain();ok(sent==0 and A.readyBuy,'validation never buys')
A:RenderListAcquisition(p);ok(not p.buyAll.disabled,'first stack enabled')
hardware=true;p.buyAll.scripts.OnClick();hardware=false
ok(sent==1 and A.trade,'one click one purchase')
p.buyAll.scripts.OnClick();ok(sent==1,'pending receipt blocks duplicate')
table.remove(LIST,purchasedIndex);TOTAL=1
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
p.buyAll.scripts.OnClick();ok(sent==1 and not A.trade,'click between receipt and next scan cannot rebuy old row')
drain()
advance(2);readyPage();drain();ok(sent==1 and A.readyBuy,'second stack waits for click')
A:RenderListAcquisition(p);ok(not p.buyAll.disabled,'second stack enabled')
hardware=true;p.buyAll.scripts.OnClick();hardware=false
ok(sent==2 and A.trade,'second click uses relocated native index')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
ok(not A.procurement and sent==2,'queue completes after receipts')
-- Same prepared queue is reachable from the profession panel's real callback.
LIST={offer(200,2,200)};TOTAL=1
quote.plans[1].rows={A:ReadRow('list',1)};quote.cost=200
ok(A:BuyMaterialQuote(quote,1000),'profession queue started')
local prof=A.panels.Professions;A.procurement.panel=prof
advance(2);drain();readyPage();drain();A:RenderProfessions()
ok(not prof.buyButton.disabled,'profession stack button enabled')
hardware=true;prof.buyButton.scripts.OnClick();hardware=false
ok(sent==3,'profession click submits')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
return n

