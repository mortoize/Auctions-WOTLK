local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local checks=0
local function ok(v,msg) assert(v,msg); checks=checks+1 end
local function eq(a,b,msg) ok(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local function finish()
 for i=1,1000 do if not A.scan then break end; advance(.05); A:ScanTick() end
 ok(not A.scan,'scan terminates'); drain()
end
local before=#QUERIES
CANALL=false; A:StartScan({fast=true}); eq(A.scan,nil,'server gate respected'); eq(#QUERIES,before,'no unavailable query')
CANALL=true; LIST={}; for i=1,700 do LIST[i]=offer(50+i%3,20,10000+i) end; TOTAL=#LIST
-- An unrelated cached search remains available after price refresh.
A.results={{key='900',name='prior',count=1,buyout=100,bid=0,minBid=0,owner='X',link=link(900)}}; local previous=A.results
A:StartScan({fast=true}); A:ScanTick(); eq(QUERIES[#QUERIES][10],true,'native getAll flag'); eq(A.scan.query.full,true)
CANALL=false; CANQUERY=false -- cooldown must not block reading the response
A:Event('AUCTION_ITEM_LIST_UPDATE'); A:ScanTick(); advance(.6); A:ScanTick()
ok(A.scan and A.scan.processed<=128,'streamed per-frame batch'); eq(#A.scan.rows,0,'no raw copy')
finish(); eq(#QUERIES,before+1,'single query only'); eq(A.results,previous,'browse results preserved')
local total=0; for _,it in pairs(A:Market(false).items) do total=total+it.auctions end; eq(total,700,'all rows aggregated exactly once'); eq(A.pointCount,3,'full history for three items'); ok(A:Reference('50'),'reference populated')
-- Partial network response is not accepted as a full snapshot; timeout does not resend.
CANQUERY=true; CANALL=true; LIST={offer(77,1,900)}; TOTAL=200; A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); advance(1); A:ScanTick(); ok(A.scan,'wait for full batch'); advance(91); A:ScanTick(); drain(); eq(A.scan,nil); eq(A:Reference('77'),nil,'no invented full reference')
-- Missing data retries the native buffer without duplicating accumulated stats.
CANALL=true; LIST={offer(80,1,100),offer(80,1,200)}; LIST[2].link=nil; TOTAL=2
A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); A:ScanTick(); advance(.6); A:ScanTick(); ok(A.scan and A.scan.passes==1,'missing link retry')
LIST[2].link=link(80); finish(); local _,it=A:Reference('80'); eq(it.auctions,2,'retry no duplicate counting')
-- Persistent missing row remains partial; no full historical point.
CANALL=true; LIST={offer(81,1,100),offer(81,1,200)}; LIST[2].link=nil; TOTAL=2
A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); finish(); eq(A:Reference('81'),nil,'missing never full'); ok(A.status:find('Hiányos',1,true),'partial status explicit')
-- Foreign queries and AH close stop streaming safely.
CANALL=true; LIST={}; for i=1,1000 do LIST[i]=offer(82,1,100) end; TOTAL=1000
A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); A:ScanTick(); advance(.6); A:ScanTick(); QueryAuctionItems('foreign'); eq(A.scan,nil,'foreign request cancels fast stream'); drain(); eq(A:Reference('82'),nil)
CANALL=true; A:StartScan({fast=true}); A:ScanTick(); A:StopScan('paused'); drain(); ok(A.paused and not A.paused.fast,'resume is paged, not cooldown resend')
A.paused=nil
-- Main window filtering and explicit comparison modes.
local p=A.panels.Buy; A:LoadBrowseForm({}); A.results={}
LIST={offer(90,1,100),offer(90,20,3000),offer(90,20,4000)}
for i=1,3 do A.results[i]=A:ReadRow('list',i) end
local function settle() A:InvalidateBrowser(); A:Render(); drain(); A:Render(); drain() end
eq(p.ratioMode,'average','historical average is the default'); p.ratioMode='current'
settle(); local view=A:GetBrowserView(); eq(view.rows[1].ratio,100); eq(view.rows[2].ratio,150); eq(view.rows[3].ratio,200)
p.stackCount:SetText('20'); p.stackCount.scripts.OnTextChanged(p.stackCount,true); A:Render(); drain(); A:Render(); view=A:GetBrowserView(); eq(#view.rows,2,'main stack min immediately filters'); eq(view.rows[1].ratio,150,'minimum comes from unfiltered search, same item')
p.ratioMode='history'; settle(); eq(A:GetBrowserView().rows[1].ratio,nil,'missing history not disguised as minimum')
p.stackCount:SetText('bad'); p.stackCount.scripts.OnTextChanged(p.stackCount,true); eq(p.applied.stackMax,20,'invalid quantity does not apply')
A:BrowseTab('filters'); ok(p.advanced:IsShown() and p.pages.offers:IsShown(),'external filters keep offers visible'); A:BrowseTab('saved'); ok(p.pages.saved:IsShown() and not p.advanced:IsShown(),'saved tab exclusive'); A:BrowseTab('offers'); ok(not p.advanced:IsShown() and not p.pages.saved:IsShown(),'offers exclusive')
eq(A.window:GetWidth(),880,'compact width'); eq(A.window:GetHeight(),640,'compact height'); eq(#p.table.rows,11,'compact result rows')
-- Re-reading a growing native response resets aggregates, never combines two versions.
CANALL=true; LIST={}; for i=1,700 do LIST[i]=offer(91,1,100) end; TOTAL=700
A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); A:ScanTick(); advance(.6); A:ScanTick()
LIST[#LIST+1]=offer(91,1,100); TOTAL=701; A:Event('AUCTION_ITEM_LIST_UPDATE'); finish()
local _,changed=A:Reference('91'); eq(changed.auctions,701,'changed buffer restart counts once')
-- Explicit historical mode refreshes after the full scan commits.
A:LoadBrowseForm({}); p.applied={}; LIST={offer(91,1,200)}; A.results={A:ReadRow('list',1)}; p.ratioMode='history'; settle()
local hist=A:GetBrowserView().rows[1]; ok(hist.ratio and hist.ratio>180 and hist.ratio<220,'historical percentage from fast scan')
-- Empty reference is not a buyout; bid-only offers never get a fabricated percentage.
LIST={offer(92,1,0)}; A.results={A:ReadRow('list',1)}; p.ratioMode='current'; settle(); eq(A:GetBrowserView().rows[1].ratio,nil,'bid only no percent')
-- Full empty server response is legitimate and still only one request.
CANALL=true; LIST={}; TOTAL=0; A:StartScan({fast=true}); A:ScanTick(); A:Event('AUCTION_ITEM_LIST_UPDATE'); finish(); ok(A.status:find('Keresés kész',1,true),'empty scan completes')
return checks
