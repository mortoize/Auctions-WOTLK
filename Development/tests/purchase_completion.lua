local A=MortoizesAuctions
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain()
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local p=A.panels.Lists
A.db.lists.test={{key='200',name='Item200',quantity=1,scope='bags',cap=0}}
p.name:SetText('test');A:ShowWindow('Lists')
LIST={offer(200,1,100)};TOTAL=1
A:StartListPriceScan();readyPage();drain()
p.buyAll.scripts.OnClick();advance(2);readyPage();drain()
p.buyAll.scripts.OnClick();ok(A.trade,'last purchase sent')
ERR_ITEM_NOT_FOUND='The item was not found.'
LIST={offer(200,1,120)}
A:TradingEvent('UI_ERROR_MESSAGE',ERR_ITEM_NOT_FOUND);drain()
ok(A.procurement and not A.procurement.buying and A.scan,'last unavailable offer starts remaining-material quote')
advance(2);readyPage();drain();A:RenderShoppingList(p);A:RenderActionButtons()
ok(not A:ListBusy(),'replacement pricing releases busy state')
ok(p.quote and p.quote.cost==120 and not p.buyAll.disabled,'replacement quote enables purchase')
ok(not p.quoteButton.disabled and not A.window.scanButton.disabled,'normal controls released')
local _,caption=A:ProgressState();ok(caption:find('Árak készen',1,true),'terminal bar shows pricing result rather than old partial scan')
-- Last offer gone and no replacement: bounded refresh, usable search controls.
p.buyAll.scripts.OnClick();advance(2);readyPage();drain();p.buyAll.scripts.OnClick()
LIST={};TOTAL=0
A:TradingEvent('UI_ERROR_MESSAGE',ERR_ITEM_NOT_FOUND);drain();advance(2);readyPage();drain()
A:RenderShoppingList(p);A:RenderActionButtons()
ok(not A:ListBusy() and p.buyAll.disabled and not p.quoteButton.disabled,'no offers ends cleanly with price refresh available')
_,caption=A:ProgressState();ok(caption:find('Nincs megfelelő ajánlat',1,true),'no-offer result explains next action')
-- Found is a successful validation, not an incomplete scan.
A.operationResult=nil;A.scanProgress={reason='found',processed=71,total=72}
local _,_,state=A:ProgressState();ok(state=='complete','71 rows before match is not a partial-scan failure')
return n
