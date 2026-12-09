local A=MortoizesAuctions
local checks=0
local function ok(value,msg) assert(value,msg);checks=checks+1 end
local function eq(v,w,msg) ok(v==w,msg..': expected '..tostring(w)..', got '..tostring(v)) end
local function click(button) button.scripts.OnClick(button) end
local function selectChoice(button,value)
 click(button)
 for i,entry in ipairs(A.choiceMenu.entries) do if entry[1]==value then click(A.choiceMenu.rows[i]);return end end
 error('Missing choice '..value)
end
local function event(name,...)
 for _,f in ipairs(FRAMES) do
  if f.registered and f.registered[name] and f.scripts.OnEvent then f.scripts.OnEvent(f,name,...) end
 end
end
local function supplyTick(dt)
 CLOCK=CLOCK+dt
 for _,f in ipairs(FRAMES) do
  if f:IsShown() and f.registered and f.registered.ITEM_LOCK_CHANGED and f.scripts.OnUpdate then f.scripts.OnUpdate(f,dt) end
 end
end
Skillet=nil
NATIVE_PROFESSION='Tailoring'
GetTradeSkillTools=function(i) if i==4 then return 'Needle',1,'Loom',1 end end
GetTradeSkillDescription=function(i) if i==4 then return 'A practical garment.' end end
GetTradeSkillCooldown=function(i) if i==4 then return 120 end end
local nativeInfo=GetTradeSkillInfo
GetTradeSkillInfo=function(i) local name,kind,_,open=nativeInfo(i);return name,kind,i==2 and 5 or 0,open end
GetTradeSkillListLink=function() return '|Htrade:197|h[Tailoring]|h' end
local shared;ChatEdit_InsertLink=function(value) shared=value;return true end
INIT();drain()
local route=A:ProfessionRoute('197')
A:ShowRecipePicker(route.id);local f=A.recipePicker;local p=A.workshop
selectChoice(f.sort,'name')
f.grouped:SetChecked(false);click(f.grouped)
eq(f.filtered[1].index,2963,'ascending recipe name')
click(f.direction);eq(f.filtered[1].index,2385,'descending recipe name')
ITEMINFO={[2568]={quality=4,requiredLevel=7},[2996]={quality=1,requiredLevel=1}}
for _,sort in ipairs({'quality','required','difficulty','native','book'}) do
 selectChoice(f.sort,sort)
 if sort=='quality' or sort=='required' then eq(f.filtered[1].index,2385,'sort by crafted item '..sort) end
end
selectChoice(f.sort,'name')
f.search:SetText('Brown');f.scripts.OnUpdate(f,.3)
f.selectedIndex=2385;A:RenderRecipePicker()
click(f.materialRows[1]);eq(f.selectedIndex,2963,'reagent opens own producer despite search')
click(f.back);eq(f.selectedIndex,2385,'restore original recipe');eq(f.search:GetText(),'Brown','restore search')
click(f.detailsButton);local d=f.details
ok(d.text:GetText():find('Needle, Loom',1,true),'required tools');ok(d.text:GetText():find('2 min',1,true),'remaining cooldown')
ok(d.text:GetText():find('A practical garment.',1,true),'recipe description')
selectChoice(d.item,'2320');d.note:SetText('Buy thread here');click(d.save)
eq(A.db.workshopNotes['2320'],'Buy thread here','per-item note survives reopen')
ok(A:WorkshopItemText('2320',true):find('Buy thread here',1,true),'note in item tooltip')
d.note:SetText('');click(d.save);eq(A.db.workshopNotes['2320'],nil,'empty note removes record')
d:Hide();click(f.chat);eq(shared,'enchant:2385','recipe chat link from snapshot')
click(f.professionLink);ok(shared:find('trade:197',1,true),'profession chat link from open profession')
click(f.rescan);ok(A:RecipeByID(2385),'rescan from workshop')
local char=A.db.characters[A:Character()]
BAGS={[0]={{id=2996,count=1}}};A:SnapshotBags(false)
f.selectedIndex=2385;f.count:SetText('3');click(p.add)
local q=A:CraftQueue(route)
eq(#q,2,'adds just missing intermediate and parent');eq(q[1].id,2963,'intermediate goes first')
eq(q[1].count,2,'owned bolt reserved once');eq(q[2].count,3,'desired vests')
click(p.export);local list=A.db.lists[A.lastImportedListName]
local function amounts(entries) local m={};for _,r in ipairs(entries) do m[r.key]=r.quantity end;return m end
eq(amounts(list)['2589'],4,'external linen for two missing bolts')
for _,r in ipairs(list) do if r.key=='2320' then
 eq(r.scope,'bank','new queue shopping counts bank');ok(r.queueDemand,'queue list tracks receipts')
 A:RecordListPurchase('2320',1);eq(A:AcquisitionMissing(r),2,'auction quote credits confirmed mail');char.listIncoming={}
end end
for _,r in ipairs(list) do if r.key=='2320' then r.cap=673 end end
A:QueueCraft(route,2385,1);click(p.export);list=A.db.lists[A.lastImportedListName]
eq(amounts(list)['2320'],4,'re-export updates quantities under stable signature')
eq(amounts(list)['2589'],6,'re-export expands only remaining deficit')
for _,r in ipairs(list) do if r.key=='2320' then eq(r.cap,673,'re-export retains bid cap') end end
click(p.clear);eq(#q,0,'clear queue on panel')
ok(A:RefreshQueueShoppingList(list),'linked list refreshes after clearing queue')
eq(#list,0,'empty queue cannot buy from an older quote')
ok(not A:ProcurementNeedsOffer({limits={['2320']={queueDemand=true}},listName=A.lastImportedListName},{key='2320',count=1}),'final offer check rejects stale queue purchase')
f.search:SetText('');f.selectedIndex=2963;A:RenderRecipePicker();click(p.addAll)
eq(q[1].count,5,'queue all uses native craft count');click(p.addAll);eq(#q,1,'queue all twice reserves the same stock once');ok(not A:ActiveCraftQueue(),'queue all does not start')
click(p.clear)
A.db.settings.queueComponents=false
A:QueueCraft(route,2385,5)
BAGS={[0]={{id=2996,count=5}},[-1]={{id=2320,count=8}}}
local sizes={[0]=3,[-1]=1}
GetContainerNumSlots=function(b) return sizes[b] or 0 end
GetContainerNumFreeSlots=function() return 2,0 end
local cursor
GetCursorInfo=function() return cursor and 'item' end
ClearCursor=function() cursor=nil end
local moves=0
SplitContainerItem=function(b,s,n) local r=BAGS[b][s];cursor={id=r.id,count=n};r.count=r.count-n end
PickupContainerItem=function(b,s)
 if cursor then
  BAGS[b]=BAGS[b] or {}
  local r=BAGS[b][s]
  if r then r.count=r.count+cursor.count else BAGS[b][s]=cursor end
  cursor=nil;moves=moves+1
 else cursor=BAGS[b][s];BAGS[b][s]=nil end
end
local alt=GetRealmName()..'/Alt'
A.db.nativeRecipes[alt]={recipes=A:Copy(A:OwnRecipes()),at=A:Now()}
A.db.characters[alt]={bags={},bank={},craftQueues={[197]={{id=2385,count=10}}}}
A.crafterIndex=nil
A.db.settings.showBankSupplies=true
event('BANKFRAME_OPENED');local supplies=A.queueSupplies
ok(supplies:IsShown() and supplies.context=='bank','bank opens queue list')
supplies.all:SetChecked(true);click(supplies.all)
local rows=A:QueueSupplyRows(true)
eq(#rows,3,'includes alt requirements separately')
ok(A:WorkshopItemText('2568',true):find('Alt, Mortoize',1,true),'realm crafter names sorted')
click(supplies.withdraw);eq(moves,1,'bank transfer once')
eq(BAGS[-1][1].count,3,'bank withdraws only local shortfall');eq(BAGS[0][2].count,5,'items reach actual bag')
event('BAG_UPDATE',0);supplyTick(.4);supplyTick(.4);eq(moves,1,'no duplicate bank transfer')
event('BANKFRAME_CLOSED');ok(not supplies:IsShown(),'context window closes with bank')
-- A limited budget, ten-unit bundles, and extended-cost offers on the same vendor.
BAGS[0][2]=nil;BAGS[-1]={};A:SnapshotBags(true);A:SnapshotBags(false)
A:EditCraftQueue(route,1,'clear');A:QueueCraft(route,2385,23)
local offers={{id=2996,price=1,bundle=1,stock=-1,extended=true},{id=2320,price=15,bundle=10,stock=-1}}
GetMerchantNumItems=function() return #offers end
GetMerchantItemLink=function(i) return link(offers[i].id) end
GetMerchantItemInfo=function(i) local o=offers[i];return 'reagent',1,o.price,o.bundle,o.stock,true,o.extended end
local buys={};BuyMerchantItem=function(i,packs) buys[#buys+1]={i,packs} end
MONEY=20;event('MERCHANT_SHOW');eq(#buys,0,'default merchant never spends on open')
click(supplies.buy);eq(buys[1][1],2,'skip extended cost');eq(buys[1][2],1,'afford one complete bundle')
click(supplies.buy);event('BAG_UPDATE',0);supplyTick(.4);eq(#buys,1,'unconfirmed request is not repeated')
BAGS[0][2]={id=2320,count=10};MONEY=5;event('BAG_UPDATE',0);supplyTick(.4);eq(#buys,1,'confirmed batch stops when money runs out')
MONEY=100;offers[2].stock=10;A.db.settings.vendorAutobuy=true;event('MERCHANT_CLOSED');event('MERCHANT_SHOW')
eq(#buys,1,'automatic mode skips scarce stock')
click(supplies.buy);eq(buys[2][2],1,'explicit buy respects limited stock')
event('MERCHANT_CLOSED');supplyTick(8);eq(#buys,2,'closing merchant cancels pending continuation')
offers[2].stock=-1;A:RecordListPurchase('2320',13);event('MERCHANT_SHOW');eq(#buys,2,'confirmed incoming stock prevents rebuy')
event('MERCHANT_CLOSED');A.db.settings.showAHSupplies=true
event('AUCTION_HOUSE_SHOW');ok(supplies:IsShown() and supplies.context=='ah','opt-in automatic AH view')
event('AUCTION_HOUSE_CLOSED');SlashCmdList.MORTOIZEAUCTIONS('shopping');ok(supplies:IsShown() and not supplies.context,'standalone slash entry')
-- Controls registered after opening use the normal sort menu and pooled rows.
local actionId,shown,hidden
A:RegisterWorkshopExtension('sample',{label='Sample',sortKey=function(r) return r.id end,
 recipeLabel=function() return '+' end,reagentLabel=function() return '*' end,details=function() return 'Extension detail' end,
 rowShown=function() shown=true end,rowHidden=function() hidden=true end,action=function(r) actionId=r.id end})
A:ShowRecipePicker(route.id)
selectChoice(f.sort,'ext/sample');eq(f.filtered[1].index,2963,'registered sort is wired')
selectChoice(f.actions,'sample');eq(actionId,f.selectedIndex,'extension action receives selected recipe')
ok(f.rows[1].nameText:GetText():find('+',1,true),'extension row label')
ok(f.materialRows[1].nameText:GetText():find('*',1,true),'extension ingredient label')
click(f.detailsButton);ok(d.text:GetText():find('Extension detail',1,true),'extension details')
ok(shown and hidden,'pooled row lifecycle callbacks')
eq(#A:WorkshopCharacters(),2,'own and realm alt available')
eq(A:WorkshopCharacterProfessions(alt)[1],'Tailoring','stored professions')
eq(#A:WorkshopCharacterRecipes('WrongRealm/Alt'),0,'cross-realm data excluded')
local copies=A:WorkshopCharacterRecipes(alt,'Tailoring');copies[1].name='changed'
ok(A:WorkshopCharacterRecipes(alt,'Tailoring')[1].name~='changed','API does not mutate saved snapshots')
ok(A.db.settings.queueComponents==false,'component toggle retained')
-- An already open native panel can bypass the presenter when changing professions.
local host=CreateFrame('Frame',nil,UIParent);host:SetPoint('LEFT',UIParent,'LEFT',42,0)
host:EnableMouse(true);host:SetAlpha(.7)
local nativeControl=CreateFrame('Button',nil,host);nativeControl:EnableMouse(true)
TradeSkillFrame=host;event('TRADE_SKILL_SHOW')
eq(host:GetAlpha(),0,'already-visible native frame cannot draw');ok(not nativeControl:IsMouseEnabled(),'native controls cannot intercept clicks')
eq(select(4,host:GetPoint()),42,'native anchor is independent of visual ownership')
event('TRADE_SKILL_CLOSE');eq(host:GetAlpha(),.7,'restore native display settings');ok(nativeControl:IsMouseEnabled(),'restore hit targets')
-- No partial split or cursor overwrite without an eligible destination.
A:EditCraftQueue(route,1,'clear');A:QueueCraft(route,2385,2)
BAGS={[0]={{id=2996,count=2}},[-1]={{id=2320,count=4}}};sizes[0]=1;sizes[-1]=1
event('BANKFRAME_OPENED');click(supplies.withdraw);eq(BAGS[-1][1].count,4,'full bags keep source stack')
sizes[0]=2;cursor={id=99,count=1};click(supplies.withdraw);eq(cursor.id,99,'foreign cursor preserved');eq(moves,1,'no move with full bags or occupied cursor')
cursor=nil;event('BANKFRAME_CLOSED')
-- An uncertain receipt times out without issuing an automatic retry.
BAGS[-1]={};A:SnapshotBags(true);char.listIncoming={};A.db.settings.vendorAutobuy=false
event('MERCHANT_SHOW');click(supplies.buy);local sent=#buys
supplyTick(6);supplyTick(6);eq(#buys,sent,'unconfirmed merchant timeout never repeats')
A:RenderQueueSupplies();ok(supplies.status:GetText():find(A:L('unconfirmed','visszaigazolva'),1,true),'timeout status visible')
event('MERCHANT_CLOSED');sizes[0]=1;event('MERCHANT_SHOW')
local beforeFull=#buys;click(supplies.buy);eq(#buys,beforeFull,'vendor skips bundle when bags have no compatible space')
-- Some minimap replacements size the minimap after ElvUI module initialization.
Minimap=CreateFrame('Frame',nil,UIParent);Minimap:SetSize(100,100)
event('PLAYER_ENTERING_WORLD')
local icon=A.professionIcons.Launcher;local oldX=select(4,icon:GetPoint())
Minimap:SetSize(160,160);A:SyncLauncherPosition()
eq(select(4,icon:GetPoint()),oldX,'minimap resize does not override launcher screen position')
-- The installed Bagnon Forever API only supplements unobserved containers.
local scans=0
BagnonDB={GetPlayerList=function() return {'Mortoize','Alt','OldAlt'} end,
 GetItemCount=function(_,item,bag,name)
  scans=scans+1
  if name=='Mortoize' then return 999 end
  if name=='OldAlt' and item==link(2320) then return bag==0 and 4 or bag==-1 and 7 or 0 end
  return 0
 end}
A.workshopStockCache=nil
local stock=A:WorkshopStock('2320')
eq(stock.all,11,'external stock fills missing characters without doubling own stock')
eq(stock.owners[GetRealmName()..'/OldAlt'].bankSource,'Bagnon','inventory source visible')
local reads=scans;A:WorkshopStock('2320');eq(scans,reads,'avoid rescanning every alt bag on hover')
eq(A:QueueSupplyRows(false)[1].owner,A:Character(),'external inventory cannot authorize alt spending')
return checks
