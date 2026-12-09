local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local clears=0;SortAuctionClearSort=function(kind) assert(kind=='list');clears=clears+1 end
TOTAL=173258;LIST={};for i=1,50 do LIST[i]=offer(200,1,100) end
A:StartScan({full=true,marketWatch=true})
A:ScanTick();A:Event("AUCTION_ITEM_LIST_UPDATE");advance(.3);A:ScanTick()
ok(A.scan.page==3464 and #QUERIES==1,'count query jumps directly to tail')
ok(not A.scan.processed and next(A.scan.stats)==nil,'discovery page not included in sample')
readyPage()
ok(A.scan and A.scan.processed==50 and A.scan.total==58,'bounded progress denominator')
local _,caption=A:ProgressState();ok(caption:find('100',1,true),'market progress explicitly bounded')
LIST={};for i=1,8 do LIST[i]=offer(201,1,120) end
TOTAL=173310 -- New listings must not extend this refresh indefinitely.
readyPage();drain()
ok(not A.scan and #QUERIES==3,'two tail pages then stop even while AH grows')
ok(QUERIES[2][7]==3464 and QUERIES[3][7]==3465 and clears==3,'clears sorting and requests tail only')
local _,it=A:Reference('200');ok(it.coverage=='partial','tail sample cannot claim full item coverage')
ok(A.scanProgress.processed==58 and A.scanProgress.complete,'bounded scan completes normally')
-- Small AH reuses discovery; no duplicate request.
QUERIES={};TOTAL=1;LIST={offer(200,1,90)}
A:StartScan({full=true,marketWatch=true});readyPage();drain()
ok(#QUERIES==1 and A.scanProgress.processed==1,'small AH single query')
-- Empty AH finishes as well.
QUERIES={};TOTAL=0;LIST={}
A:StartScan({full=true,marketWatch=true});readyPage();drain()
ok(not A.scan and #QUERIES==1 and A.scanProgress.complete,'empty AH completes')
A:ShowWindow('Market')
local originalInfo=GetItemInfo
GetItemInfo=function(v) if v=='item:39339' then return nil end;return originalInfo(v) end
A:Market(true).items['39339']={link='',days={},lastSeen=A:Now(),lastChecked=A:Now(),coverage='partial'}
A:Changed();A:Render();drain();A:Render()
local found
for _,row in ipairs(A.marketView.rows) do if row.key=='39339' then found=row end end
ok(found and found.name=='Item betöltése…' and found.link=='','uncached item never displayed as numeric ID')
GetItemInfo=originalInfo
advance(6);A:Render();drain();A:Render()
for _,row in ipairs(A.marketView.rows) do if row.key=='39339' then found=row end end
ok(found.name=='Item39339','resolved cache refreshes item name')
return n
