local A=MortoizesAuctions
INIT();drain();A.ah=true;A.marketKey=A:MarketKey()
local checks=0
local function check(v,label) assert(v,label);checks=checks+1 end
local hardware=false;local sent,index=0
PlaceAuctionBid=function(_,i) assert(hardware,'purchase left hardware callback');sent=sent+1;index=i end
LIST={offer(44,20,2000),offer(44,20,2000),offer(44,20,2000)};TOTAL=3
local quote
A:QuoteMaterials({{key='44',quantity=60,scope='bags',cap=0}},0,function(q) quote=q end)
readyPage();drain();check(quote and quote.cost==6000,'quote preserves full-stack optimum')
local first=#QUERIES
A:BuyMaterialQuote(quote,6000)
for i=1,3 do
 if A.scan then readyPage();drain() end
 check(A.readyBuy and not A.trade,'next original offer prepared')
 hardware=true;A:BuyClick(A.readyBuy.row,false,A.procurement);hardware=false
 check(sent==i and A.trade,'one click sends one stack')
 if i==2 then
  table.remove(LIST,index);TOTAL=#LIST;A:Event('AUCTION_ITEM_LIST_UPDATE')
  A:Tick(.01);check(A.trade and A.procurement.index==i,'list event does not confirm a purchase')
 end
 A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
 if i~=2 then table.remove(LIST,index);TOTAL=#LIST;A:Event('AUCTION_ITEM_LIST_UPDATE') end
 drain()
end
check(not A.procurement and sent==3,'all three stacks acknowledged')
check(#QUERIES==first+(EXPECT_OLD and 3 or 0),'same-page queue query count')
if EXPECT_OLD then return {checks=checks,queue_queries=#QUERIES-first} end
local samePageQueries=#QUERIES-first
-- Completed purchases that still linger cannot be offered as a second copy.
LIST={offer(55,1,500),offer(55,1,500)};TOTAL=2
local rows={A:ReadRow('list',1),A:ReadRow('list',2)}
local q={rows=rows,index=0,spent=0,budget=1000,buying=true}
A.procurement=q;A:ProcurementNext()
hardware=true;A:BuyClick(A.readyBuy.row,false,q);hardware=false
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED)
drain()
check(A.scan and not A.readyBuy,'unremoved purchased occurrence requires a fresh response')
check(sent==4,'no automatic resend during row settling')
LIST={offer(55,1,500)};TOTAL=1;readyPage();drain()
check(A.readyBuy and sent==4,'fresh response prepares another occurrence without casting a buy')
A:StopProcurement('cancelled');drain()
-- Buyout tolerates a changed live bid, while bid intent remains exact.
LIST={offer(56,1,900,'Trader',0)};TOTAL=1
local target=A:ReadRow('list',1);LIST[1].bid=200
local before=#QUERIES
A:PrepareBuy(target,false,false)
check(A.readyBuy and #QUERIES==before,'changed bid does not requery an unchanged buyout')
check(not A:SamePurchase(A:ReadRow('list',1),target,true),'bid mode checks changed current bid')
A.readyBuy=nil
LIST[1].buyout=1000;A:PrepareBuy(target,false,false)
check(A.scan and not A.readyBuy,'higher buyout never silently accepted')
A:StopSearch();drain()
-- Compatible broad-query page metadata is restored, including server filters.
local context=A:OfferContext({name='',class=6,minLevel=1})
target=A:ReadRow('list',1);target.queryContext=context;target.page=90;target.at=NOW
LIST={offer(99,1,100)};TOTAL=5000;before=#QUERIES
A:PrepareBuy(target,false,false)
check(A.scan.page==90 and A.scan.query.name=='' and A.scan.query.class==6,'original broad-query context restored')
local seen={}
while A.scan do
 local page=A.scan.page
 check(not seen[page],'no repeated page in preferred/exhaustive fallback');seen[page]=true
 LIST={page==2 and offer(56,1,1000) or offer(99,1,100)}
 readyPage()
end
check(A.readyBuy and #QUERIES-before==6,'preferred neighbors fall back to complete search')
A.readyBuy=nil
-- Changed native sort invalidates the hint, never the ability to search.
GetAuctionSort=function(_,i) if i==1 then return 'buyout',false end end
LIST={offer(99,1,100)};TOTAL=1
A:PrepareBuy(target,false,false)
check(A.scan.page==0 and A.scan.query.name==target.name,'incompatible sort uses fresh search context')
A:StopSearch();drain();GetAuctionSort=nil
-- Late names are incomplete data, not proof that the selected auction vanished.
LIST={offer(57,1,900,'Trader')};TOTAL=1
target=A:ReadRow('list',1);LIST[1].owner=''
A:PrepareBuy(target,false,false);readyPage()
check(A.scan and not A.readyBuy,'wait for missing seller')
LIST[1].owner='Trader';A:Event('AUCTION_ITEM_LIST_UPDATE');advance(.3);A:ScanTick();advance(.2);A:ScanTick()
check(A.readyBuy,'late seller completes original validation')
A.readyBuy=nil
-- A foreign query cancels prepared native indices; it cannot spend gold.
local oldSent=sent
QueryAuctionItems('foreign')
check(not A.readyBuy and not A.nativeOfferPage and sent==oldSent,'foreign query invalidates live page')
return {checks=checks,queue_queries=samePageQueries,confirmed_stack_purchases=3}

