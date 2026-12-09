local A=MortoizesAuctions
INIT();drain();AuctionFrame:Show();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Lists')
local n=0;local function ok(v,m) assert(v,m);n=n+1 end
local function eq(a,b,m) ok(a==b,(m or '')..' expected '..tostring(b)..' got '..tostring(a)) end
local p=A.panels.Lists
A:SaveList('Prices',{{key='200',link=link(200),quantity=2,cap=0,scope='bags'},{key='201',link=link(201),quantity=3,cap=0,scope='bags'}})
p.name:SetText('Prices');LIST={offer(200,2,300)};TOTAL=1
p.quoteButton.scripts.OnClick();A:Render()
eq(p.table.rows[1].cells[7]:GetText(),A:L('Scanning…','Keresés…'),'first item immediately active')
readyPage();drain();A:Render()
eq(p.table.rows[1].cells[4]:GetText(),A:Money(150),'unit price appears before next item finishes')
eq(p.table.rows[1].cells[5]:GetText(),A:Money(300),'planned stack cost appears incrementally')
eq(p.table.rows[2].cells[7]:GetText(),A:L('Scanning…','Keresés…'))
LIST={offer(201,3,900)};TOTAL=1;readyPage();drain();A:Render()
eq(p.table.rows[2].cells[5]:GetText(),A:Money(900));ok(p.names:GetText():find(A:Money(1200),1,true),'completed total')
A:Render();eq(p.table.rows[1].cells[5]:GetText(),A:Money(300),'price persists after completed render')
A:SaveList('Other',{{key='200',link=link(200),quantity=10,cap=0,scope='bags'}});p.name:SetText('Other');A:Render()
ok(p.table.rows[1].cells[7]:GetText()~=A:L('Quoted','Árazva'),'quote does not leak to another list');ok(p.buyAll.disabled)
p.name:SetText('Prices');LIST={offer(200,2,400)};TOTAL=1
A:RefreshList('Prices');readyPage();drain();A:Render()
eq(p.table.rows[1].cells[4]:GetText(),A:Money(200),'refresh-all publishes unit minimum immediately')
eq(p.table.rows[1].cells[5]:GetText(),'~ '..A:Money(400),'observed min total is explicitly estimated')
LIST={};TOTAL=0;readyPage();drain();A:Render()
eq(p.table.rows[2].cells[7]:GetText(),A:L('No buyout','Nincs ajánlat'));eq(p.table.rows[2].cells[5]:GetText(),'—','old cache never overrides empty fresh scan')
eq(p.table.rows[1].cells[4]:GetText(),A:Money(200),'clearing old raw rows preserves scalar price')
LIST={};TOTAL=0;p.quoteButton.scripts.OnClick();readyPage();drain();A:Render()
eq(p.table.rows[1].cells[7]:GetText(),A:L('Unavailable','Nem elérhető'));ok(A.scan,'missing first offer continues list')
LIST={offer(201,3,600)};TOTAL=1;readyPage();drain();A:Render()
eq(p.table.rows[2].cells[5]:GetText(),A:Money(600));ok(not p.buyAll.disabled,'available quoted materials are buyable')
local oldMarket=A.marketKey;A.marketKey='OtherRealm/Horde';A:Render()
eq(p.table.rows[2].cells[5]:GetText(),'—','prices isolated by market');A.marketKey=oldMarket
local paged={};local plans={}
for i=1,11 do
 local entry={key=tostring(300+i),quantity=1,cap=0,scope='bags'};paged[i]=entry
 plans[i]={entry=entry,cost=100,need=1,rows={{count=1}}}
end
A:SaveList('Paged',paged);p.name:SetText('Paged');p.quotedList='Paged';p.quotedMarket=A.marketKey;p.quotedSource=A:Copy(paged);p.quote=nil;p.quoteProgress={plans=plans,cost=1100}
A:Render();ok(p.names:GetText():find(A:Money(1100),1,true),'total includes rows outside visible page')
-- Imported raw payloads must remain readable even with an empty client cache.
local originalInfo=GetItemInfo;GetItemInfo=function() return nil end
local raw={key='41809',link='item:41809:0:0:0:0:0:0:0',name='Glacial Salmon',quantity=120,cap=0,scope='bags'}
A:SaveList('Fish Feast ×60',{raw});p.name:SetText('Fish Feast ×60');A:Render()
local shown=p.table.rows[1].cells[1]:GetText()
ok(shown:find('|h[Glacial Salmon]|h',1,true),'saved reagent name displayed before cache load')
eq(A:Key(shown),'41809','display hyperlink preserves item identity')
p.table.rows[1].scripts.OnClick();eq(p.item:GetText(),shown,'editor receives named link instead of raw payload')
local full='|cff1eff00|Hitem:41809:0:0:0:0:0:0:0|h[Glacial Salmon]|h|r'
GetItemInfo=function() return 'Glacial Salmon',full end
A:Render();eq(p.table.rows[1].cells[1]:GetText(),full,'cached quality-coloured link replaces fallback')
GetItemInfo=originalInfo
-- Real buttons: selection scope, busy mutations, and global scan controls.
A:StopSearch();drain();A:Render()
ok(not A.panels.Lists.skilletRecipe,'only header owns recipe browser action')
p.name:SetText('Fish Feast ×60');A:Render();p.table.rows[1].scripts.OnClick();A:Render();ok(not p.removeSelected.disabled)
p.name:SetText('Prices');A:Render();ok(p.removeSelected.disabled,'old-list selection cannot delete from new list')
local length=#A.db.lists.Prices;p.removeSelected.scripts.OnClick();eq(#A.db.lists.Prices,length)
p.name:SetText('Fish Feast ×60');A:Render();p.table.rows[1].scripts.OnClick()
ok(A:StartScan({name='buttons'}));A:Render();ok(p.saveItem.disabled and p.newList.disabled and p.deleteList.disabled and p.removeSelected.disabled)
local lists=A:Count(A.db.lists);p.newList.scripts.OnClick();p.deleteList.scripts.OnClick();eq(A:Count(A.db.lists),lists,'busy handlers cannot mutate lists')
ok(A.window.scanButton.disabled);ok(not A.window.pauseButton.disabled)
A.window.pauseButton.scripts.OnClick();A:Render();ok(A.paused);eq(A.window.pauseButton:GetText(),A:L('Resume','Folytatás'))
A.window.pauseButton.scripts.OnClick();ok(A.scan);A.window.stopButton.scripts.OnClick();drain();A:Render();ok(A.window.pauseButton.disabled and A.window.stopButton.disabled)
A.procurement={};A.scan={query={private=true}};A:RenderActionButtons();ok(A.window.pauseButton.disabled,'private material scans are not resumable')
A.window.pauseButton.scripts.OnClick();ok(A.procurement and A.scan,'disabled pause handler leaves acquisition intact');A.procurement=nil;A.scan=nil
A.trade={kind='post'};A:RenderActionButtons();ok(not A.window.stopButton.disabled);A.window.stopButton.scripts.OnClick();ok(CALLS.stop,'header stop cancels multistack posting');A.trade=nil
return n
