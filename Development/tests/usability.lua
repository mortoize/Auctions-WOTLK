local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local n=0
local function ok(v,msg) assert(v,msg); n=n+1 end
local function eq(a,b,msg) ok(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Buy
local base=#A:Categories()
A:ChooseCategory({class=2,name='Armor'}); local expanded=#A:Categories(); ok(expanded>base)
A:ChooseCategory({class=2,subclass=5,name='Plate'}); ok(#A:Categories()>expanded)
A:ChooseCategory({class=2,subclass=5,invType=1,slot='INVTYPE_HEAD',name='Head'})
p.categoryOffset=20; A:ChooseCategory({class=2,name='Armor'}); eq(#A:Categories(),base,'parent click collapses descendants'); eq(p.category.class,2); eq(p.category.subclass,nil,'collapsed parent selects parent filter'); eq(p.categoryOffset,0,'scroll clamped')
A:ChooseCategory({class=2,name='Armor'}); eq(#A:Categories(),expanded,'parent reopens')
A:ChooseCategory({class=2,subclass=5,name='Plate'}); A:ChooseCategory({class=2,subclass=5,name='Plate'}); eq(#A:Categories(),expanded,'subclass toggles too')
A:LoadBrowseForm({category={class=2,subclass=5,invType=1,slot='INVTYPE_HEAD'}}); ok(#A:Categories()>expanded,'saved query reveals selected path')
-- Chat link post-hook fills active Browse without needing search-field focus.
SHIFT=true; A.itemEdit=nil; HandleModifiedItemClick(link(42)); eq(p.name:GetText(),link(42)); eq(p.category.class,nil,'incompatible plate filter cleared'); eq(p.subtab,'offers'); ok(p.name.focus,'Enter ready'); eq(A.scan,nil,'insert does not launch a query')
local count=#QUERIES; p.name.scripts.OnEnterPressed(p.name); ok(A.scan and A.scan.query.key=='42','Enter resolves exact item'); A:StopScan('cancelled'); drain()
-- Explicit chat editing keeps the link in chat, even after the search had focus.
ACTIVECHAT=CreateFrame('EditBox'); p.name:SetText('keep'); ChatEdit_InsertLink(link(43)); eq(p.name:GetText(),'keep','focused chat not stolen'); ACTIVECHAT=nil
A:ShowWindow('Sell'); HandleModifiedItemClick(link(44)); eq(p.name:GetText(),'keep','other auction tab not redirected')
A:ShowWindow('Buy'); A:BrowseTab('filters'); HandleModifiedItemClick(link(45)); eq(p.subtab,'offers'); eq(p.name:GetText(),link(45))
-- Own auction result rows also route Shift-click, ordinary clicks still select.
A.results={{key='46',link=link(46),name='Item46',count=1,buyout=100,minBid=50,bid=0,owner='Trader',quality=1}}
A:ApplyBrowse(false); p.applied={}; A:InvalidateBrowser(); A:Render(); drain(); A:Render()
p.table.rows[1].scripts.OnClick(nil,'LeftButton'); eq(p.name:GetText(),link(46),'own row Shift-click')
SHIFT=false; p.table.rows[1].scripts.OnClick(nil,'LeftButton'); eq(A.selected.key,'46','normal selection remains')
-- Progress includes receiving, reading and save stages, across all tabs.
LIST={}; for i=1,50 do LIST[i]=offer(60,1,100) end; TOTAL=100
A:StartFullScan(); eq(A.scan.query.fast,nil,'safe default full scan never getAll')
local fraction,caption,state=A:ProgressState(); eq(fraction,0); eq(state,'waiting'); A:ScanTick(); eq(QUERIES[#QUERIES][10],false,'normal 50-row query')
A:Event('AUCTION_ITEM_LIST_UPDATE'); advance(.3); A:ScanTick(); advance(.2); A:ScanTick()
fraction,caption=A:ProgressState(); eq(fraction,.5,'one of two pages'); ok(caption:find('50 / 100',1,true))
A:ShowWindow('Sell'); A:Render(); eq(A.window.scanBar.value,.5,'bar survives tab switch')
readyPage(); ok(A.jobs.commit,'price save pending'); A:Tick(.01)
fraction,caption=A:ProgressState(); ok(fraction<1,'not complete while saving'); ok(caption:find('Ármentés',1,true)); drain()
fraction,caption,state=A:ProgressState(); eq(fraction,1); eq(state,'complete','100 only after saving')
A:StartFullScan(); readyPage(); A:StopScan('paused'); drain(); fraction,caption,state=A:ProgressState(); eq(state,'partial'); ok(fraction<1); ok(caption:find('Szünetel',1,true))
-- Experimental reader is wall-clock limited even at unlimited FPS.
CANALL=true; A.db.settings.scanMode='getall'; LIST={}; for i=1,100 do LIST[i]=offer(61,1,200) end; TOTAL=100
A:StartFullScan(); eq(A.scan.query.fast,true); A:ScanTick(); eq(QUERIES[#QUERIES][10],true)
A:Event('AUCTION_ITEM_LIST_UPDATE'); A:ScanTick(); advance(.6); A:ScanTick(); eq(A.scan.processed,25)
for i=1,100 do A:ScanTick() end; eq(A.scan.processed,25,'no same-time extra reads')
advance(.1); A:ScanTick(); eq(A.scan.processed,50,'25 next interval')
A:Event('AUCTION_ITEM_LIST_UPDATE'); advance(.1); A:ScanTick(); eq(A.scan.processed,75,'cache-only events do not restart complete buffer')
advance(5); A:ScanTick(); eq(A.scan,nil,'no catch-up burst, last 25 completes'); drain(); eq(select(2,A:Reference('61')).auctions,100)
return n
