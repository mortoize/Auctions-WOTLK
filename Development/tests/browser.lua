local A=MortoizesAuctions
INIT(); drain(); AuctionFrame:Show(); A:Event('AUCTION_HOUSE_SHOW'); drain()
local checks=0
local function eq(a,b,msg) assert(a==b,(msg or '')..' expected '..tostring(b)..' got '..tostring(a)); checks=checks+1 end
local function ok(a,msg) assert(a,msg); checks=checks+1 end
local function settle() A:Render(); drain(); A:Render(); drain() end
local p=A.panels.Buy
eq(p.class,nil,'no numeric category field'); eq(p.quality.value,-1); eq(p.advanced:IsShown(),false); eq(p.planner,nil,'stack planner removed')
A:ChooseCategory({class=2,name='Armor'}); local categories=A:Categories(); local plate
for _,n in ipairs(categories) do if n.name==A:CategoryLabel('Plate') then plate=n end end; ok(plate,'plate in real API taxonomy'); A:ChooseCategory(plate)
local head,shoulder; for _,n in ipairs(A:Categories()) do if n.name==A:CategoryLabel('Head') then head=n elseif n.name==A:CategoryLabel('Shoulder') then shoulder=n end end
eq(head.invType,1,'head query pair index'); eq(shoulder.invType,3,'hidden slot does not renumber index')
A:ChooseCategory(head); ok(p.path:GetText():find(A:CategoryLabel('Armor')..' > '..A:CategoryLabel('Plate')..' > '..A:CategoryLabel('Head'),1,true),'category breadcrumb')
p.quality:SetValue(4); p.min:SetText('80'); p.max:SetText('80'); p.stat1:SetValue('ITEM_MOD_DEFENSE_SKILL_RATING_SHORT'); p.statMin1:SetText('1')
ITEMINFO={}; ITEMSTATS={}
for id=101,108 do ITEMINFO[id]={quality=4,itemLevel=245,requiredLevel=80,class='Armor',subclass='Plate',slot='INVTYPE_HEAD',maxStack=1}; ITEMSTATS[id]={ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=60,ITEM_MOD_STAMINA_SHORT=90} end
ITEMINFO[102].quality=3; ITEMSTATS[103]={ITEM_MOD_STAMINA_SHORT=90}; ITEMINFO[104].requiredLevel=78; ITEMINFO[105].slot='INVTYPE_CHEST'; ITEMINFO[106].subclass='Cloth'; ITEMSTATS[107]=false; ITEMINFO[108].requiredLevel=70
LIST={}; for id=101,108 do local r=offer(id,1,10000+(id-101)*1000); r.quality=ITEMINFO[id].quality; LIST[#LIST+1]=r end; TOTAL=#LIST
A:ApplyBrowse(true); A:ScanTick(); local q=QUERIES[#QUERIES]
eq(q[2],80,'level range sent to server and verified locally'); eq(q[3],80); eq(q[4],1,'inventory query index'); eq(q[5],2); eq(q[6],5); eq(q[9],4,'epic quality sent')
A:Event('AUCTION_ITEM_LIST_UPDATE'); advance(.3); A:ScanTick(); advance(.2); A:ScanTick(); drain(); settle()
local view=A:GetBrowserView(); eq(#view.rows,1,'only epic level80 plate head with defense matches'); eq(view.rows[1].key,'101'); eq(view.unknown,1,'uncached stat is explicitly unknown'); eq(A.pointCount,0,'filtered scan not full price history')
ITEMSTATS[107]={ITEM_MOD_DEFENSE_SKILL_RATING_SHORT=42}; advance(2); A:BrowserTick(); settle(); eq(#A:GetBrowserView().rows,2,'late cached stats retried')
p.statMin1:SetText('50'); A:ApplyBrowse(false); settle(); eq(#A:GetBrowserView().rows,1,'stat minimum enforced')
p.stat2:SetValue('ITEM_MOD_STAMINA_SHORT'); p.statMin2:SetText('100'); A:ApplyBrowse(false); settle(); eq(#A:GetBrowserView().rows,0,'second stat AND')
p.statMin2:SetText('80'); p.itemMin:SetText('250'); A:ApplyBrowse(false); settle(); eq(#A:GetBrowserView().rows,0,'ilvl separate from required level')
p.itemMin:SetText('200'); A:ApplyBrowse(false); settle(); eq(#A:GetBrowserView().rows,1)
local form=A:ReadBrowseForm(); A.db.searches.Tank=A:Copy(form); A:LoadBrowseForm({}); eq(p.category.class,nil); A:LoadBrowseForm(A.db.searches.Tank); eq(p.category.invType,1); eq(p.stat1.value,'ITEM_MOD_DEFENSE_SKILL_RATING_SHORT'); eq(p.min:GetText(),'80')
p.min:SetText('81'); local invalid,err=A:ReadBrowseForm(); eq(invalid,nil,'invalid required level refused'); ok(err); p.min:SetText('80')
-- Name-free gem browsing uses client categories, not item-name guesses.
A:LoadBrowseForm({}); A:ChooseCategory({class=10,subclass=1,name='Red',depth=1}); form=A:ReadBrowseForm(); eq(form.query.name,''); eq(form.query.class,10); eq(form.query.subclass,1)
local r={key='200',name='Ruby',count=5,buyout=1000,minBid=100,bid=0,increment=1,quality=4,owner='Trader',reference=100}
local info={maxStack=20,itemLevel=80,requiredLevel=1,stats={}}
eq(A:MatchesBrowse(r,{stackMode='single'},info),false)
eq(A:MatchesBrowse(r,{stackMode='full'},info),false); r.count=20; eq(A:MatchesBrowse(r,{stackMode='full'},info),true)
eq(A:MatchesBrowse(r,{stackMin=21},info),false); eq(A:MatchesBrowse(r,{stackMax=19},info),false)
eq(A:MatchesBrowse(r,{unitMax=49},info),false); eq(A:MatchesBrowse(r,{unitMax=50},info),true)
eq(A:MatchesBrowse(r,{stackPriceMax=999},info),false); eq(A:MatchesBrowse(r,{referenceMax=49},info),false)
eq(A:MatchesBrowse(r,{seller='trad'},info),true); eq(A:MatchesBrowse(r,{seller='other'},info),false)
r.owner='Mortoize'; eq(A:MatchesBrowse(r,{noOwn=true},info),false); r.owner='Trader'
r.buyout=0; eq(A:MatchesBrowse(r,{buyOnly=true},info),false); r.buyout=1000
eq(A:MatchesBrowse(r,{exactName=true,name='Ruby'},info),true); eq(A:MatchesBrowse(r,{exactName=true,name='Ru'},info),false)
eq(A:MatchesBrowse(r,{stat1='ITEM_MOD_DEFENSE_SKILL_RATING_SHORT'},nil),nil,'missing metadata is not zero defense')
-- Both sort directions; absent buyouts never appear as cheap zero prices.
local sorted; local rows={{name='B',count=5,buyout=1000},{name='A',count=1,buyout=300},{name='C',count=1,buyout=0}}
A:SortRows(rows,'unit',false,function(t) sorted=t end); drain(); eq(sorted[1].name,'B'); eq(sorted[3].name,'C')
A:SortRows(rows,'unit',true,function(t) sorted=t end); drain(); eq(sorted[1].name,'A'); eq(sorted[3].name,'C')
A:SortRows(rows,'count',true,function(t) sorted=t end); drain(); eq(sorted[1].count,5)
-- Header x positions derive from the same widths as data cells.
for i,cell in ipairs(p.table.rows[1].cells) do eq(p.table.headerCells[i].point[2],174+cell.point[2],'aligned column '..i) end
-- Drop-down selects an actual value and does not alter it when selecting itself.
p.quality.scripts.OnClick(); eq(A.choiceMenu.owner,p.quality); A.choiceMenu.rows[6].scripts.OnClick(); eq(p.quality.value,4,'select Epic by label'); eq(A.choiceMenu:IsShown(),false)
-- Appraiser: bag list and competition coexist; changing price units preserves total.
A:LoadBrowseForm({}); A:ShowWindow('Sell'); local s=A.panels.Sell
ITEMINFO[200]={quality=1,itemLevel=80,requiredLevel=1,class='Trade Goods',subclass='Other',maxStack=20}; BAGS[0]={{id=200,count=40}}
A:SnapshotBags(false); LIST={offer(200,20,20000)}; TOTAL=1
A:SelectSellItem({key='200',link=link(200),bag=0,slot=1}); readyPage(); drain(); A:Render()
eq(#s.competition,1); ok(s.bags.rows[1]:IsShown() and s.table.rows[1]:IsShown(),'inventory and competition visible together'); ok(s.receipt:GetText():find('Letét',1,true),'deposit receipt')
local stack,stacks,bid,buy=A:SellFormPrices(); eq(stack,20); eq(buy,19900,'undercut per item converted to stack')
s.priceMode.scripts.OnClick(); A.choiceMenu.rows[2].scripts.OnClick(); local _,_,_,perUnitBuy=A:SellFormPrices(); eq(perUnitBuy,18000,'unit mode quantizes to silver')
s.priceMode.scripts.OnClick(); A.choiceMenu.rows[2].scripts.OnClick(); local _,_,_,same=A:SellFormPrices(); eq(same,perUnitBuy,'selecting same price mode is idempotent')
s.buy:SetText('50'); s.buy.scripts.OnTextChanged(s.buy,true); A:RefreshSellOffers(); readyPage(); drain(); eq(s.buy:GetText(),'50','manual price survives competitor refresh')
eq(s.rules:IsShown(),false,'advanced pricing not on default screen'); ok(s.table~=s.bags,'separate task panels')
return checks
