local A=MortoizesAuctions
INIT();drain()
local n=0
local function check(ok,message) assert(ok,message);n=n+1 end
local function drawBuy()
 A:RenderBuy();drain();A:RenderBuy()
end

-- A grouped offer can be on an earlier server page. Select and buy through the UI.
A:Event('AUCTION_HOUSE_SHOW');drain()
local buy=A.panels.Buy
local target=offer(200,1,500,'First')
LIST={target,offer(200,1,700,'Second')};TOTAL=2
A:StartScan({name=''});readyPage();drain()
buy.cheapestOnly:SetChecked(true);buy.cheapestOnly.scripts.OnClick();drawBuy()
check(buy.table.count==1,'grouped view')
LIST={offer(201,1,800)};TOTAL=1
buy.table.rows[1].scripts.OnClick();A:Tick(.01);A:RenderBuy()
check(A.scan and A.scan.query.browseLocate and buy.buyButton.disabled,'selection locates off-page representative')
LIST={target};readyPage();drain();A:RenderBuy()
check(A.selected and A.selected.owner=='First' and not buy.buyButton.disabled and not CALLS.buy,'selection survives verification')
LIST={offer(200,1,600,'Changed'),target}
buy.buyButton.scripts.OnClick()
check(CALLS.buy and CALLS.buy[2]==2 and CALLS.buy[3]==500,'one hardware click buys exact stack after index shifts')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain();drawBuy()
check(buy.table.rows[1].data.owner=='Second','remaining representative visible')
buy.table.rows[1].scripts.OnClick();A:Tick(.01)
A:ShowWindow('Lists')
check(not A.scan and not A.readyBuy,'tab switch cancels interactive verification')

-- Upgrading an old recipe list: pendingBuy alone never represents a real item.
local p=A.panels.Lists
local row={key='2672',quantity=3,scope='bags',cap=0,pendingBuy=3,pendingStock=0,name='Stringy Wolf Meat'}
local list={row,recipe={name='Meal',identity='fixture',count=1,reagents={{2672,3,'Stringy Wolf Meat'}}}}
A.db.lists.Meal=list;A:InitStorage();A:ListRecipe(list)
check(A:AcquisitionMissing(row)==3,'legacy phantom cleared')
p.name:SetText('Meal')
A:RecordListPurchase('2672',3)
check(A:AcquisitionMissing(row)==0,'confirmed recent buy protects against duplicate purchases')
local character=A.Character;A.Character=function() return 'Other/Character' end
check(A:AcquisitionMissing(row)==3,'per-character deliveries');A.Character=character
LIST={offer(2672,3,600)};TOTAL=1
p.quoteButton.scripts.OnClick();check(A.scan and A.scan.query.key=='2672','refresh even when deliveries cover target')
readyPage();drain();A:RenderShoppingList(p)
local cells=p.table.rows[1].cells
check(cells[4]:GetText()==A:Money(200) and p.quote.cost==0 and #p.quote.plans==0,'fresh price without duplicate purchase plan')
check(not cells[7]:GetText():find('postán',1,true),'unobserved credit not labeled as mailbox stock')
A:Event('MAIL_SHOW');advance(61);A:ReadMail()
check(A:ListIncoming('2672')==3,'opening before first server update cannot clear receipts')
A:Event('MAIL_INBOX_UPDATE');local numbers=GetInboxNumItems;GetInboxNumItems=function() return 0,51 end
A:ReadMail();check(A:ListIncoming('2672')==3,'partial inbox cannot clear receipts');GetInboxNumItems=numbers
INBOX={{typ='buyer',id=2672,count=1,bid=600}}
local attachment=GetInboxItemLink;GetInboxItemLink=function() return nil end
A:ReadMail();check(A:ListIncoming('2672')==3,'unresolved attachment cannot erase an expected delivery')
GetInboxItemLink=attachment
INBOX={{typ='buyer',id=2672,count=3,bid=600}}
A:ReadMail();local pending,seen=A:ListIncoming('2672')
check(pending==3 and seen==3,'count observed physical attachments')
INBOX[1].count=2;A:ReadMail();BAGS[0]={{id=2672,count=1}};A:SnapshotBags(false)
check(A:ListIncoming('2672')==2 and A:AcquisitionMissing(row)==0,'collect one item without deducting twice')
INBOX={};A:ReadMail();A:Event('MAIL_CLOSED');drain()
check(A:ListIncoming('2672')==0 and A:AcquisitionMissing(row)==2,'empty verified inbox restores actual missing quantity')
A:RecordListPurchase('2672',1);advance(3601)
check(A:ListIncoming('2672')==0,'unverified delivery expires without a mailbox visit')
BAGS[0]={{id=2672,count=3}};A:SnapshotBags(false)
LIST={};TOTAL=0;p.quoteButton.scripts.OnClick();readyPage();drain();A:RenderShoppingList(p)
check(cells[4]:GetText()=='—' and #p.quote.plans==0,'fully stocked item checked even if no new offer exists')

-- Guide navigation can select a later ingredient. The browser handles learned
-- recipes and materials with no entry in the guide dataset.
A:Event('AUCTION_HOUSE_CLOSED');drain()
MortoizeCarboniteRevisited={};LOAD_FARM_ATLAS()
A:ShowProfessionGuide();local guide=A.professionGuide
guide.route:SetValue('171');guide.manual=true;guide.skill:SetText('1');A:RenderProfessionGuide()
local step={};for _,material in ipairs(guide.materials) do step[material.key]=true end
guide.farmTab.scripts.OnClick()
local later
for i,material in ipairs(guide.listRows) do
 if not step[material.key] then later=i;break end
end
check(later~=nil,'remaining route provides later farm materials')
guide.scroll:SetValue(math.min(later-1,#guide.listRows-6))
guide.rows[later-guide.offset].scripts.OnClick()
check(guide.selected==guide.listRows[later].key,'scroll and select later material')
table.insert(NATIVE_RECIPES.Cooking,{id=2542,name='Goretusk Liver Pie',output=724,min=1,max=1,reagents={{723,'Goretusk Liver',1}}})
guide.browseRecipes.scripts.OnClick()
local f=A.recipePicker;f.profession:SetValue('Cooking');f.search:SetText('Goretusk Liver Pie');f.search.scripts.OnTextChanged()
local material=f.materialRows[1]
check(f:IsShown() and material.data and not A.professionData.items['723'] and A:HasFarmSites('723'),'mapped material outside guide on a learned recipe')
local called
A.CarboniteMap=function() return {} end
A.GoToFarm=function(_,key,name) called=key..'/'..name end
material.scripts.OnClick(material)
check(called=='723/Goretusk Liver','recipe navigation uses actual selected ingredient outside AH')
return n
