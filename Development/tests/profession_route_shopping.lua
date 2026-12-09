local A=MortoizesAuctions
local checks=0
local function check(condition,message)
 assert(condition,message)
 checks=checks+1
end
local skill=175
function GetNumSkillLines() return 1 end
function GetSkillLineInfo() return 'Cooking',false,false,skill end
local known={}
function IsSpellKnown(id) return known[id] or false end
INIT();drain();A:Event('AUCTION_HOUSE_SHOW');drain();A:ShowWindow('Professions')
local p=A.panels.Professions
p.route:SetValue('cooking_fish')
A:LoadProfessionSelection()
local book=p.byKey['17062']
check(book and book.quantity==1 and book.name=='Recipe: Mithril Head Trout','eligible book uses recipe item ID')
check(not p.byKey['6326'],'completed step excluded')
local bound=p.byKey['43024']
check(bound and bound.source=='vendor_recipe' and bound.name=='Recipe: Firecracker Salmon','bound vendor recipe explained')
check(not A:ProfessionAuctionMaterial(bound),'bound vendor recipe cannot be auctioned')
check(not A.routeBooks[2539],'trainer recipe excluded')
A.db.settings.professionFarm=false;A.db.settings.professionVendor=false
check(A:ProfessionAuctionMaterial(book),'both material switches independent of books')
p.guideButton.scripts.OnClick()
local guide=A.professionGuide
check(guide:IsShown() and A.window:IsShown() and guide.route.value=='cooking_fish' and tonumber(guide.skill:GetText())==175,'AH guide opens with active route and current skill')
guide:Hide()
A.db.nativeRecipes={[A:Character()]={recipes={[20916]={id=20916,name='Mithril Head Trout',profession='Cooking'}}}}
A:Event('SPELLS_CHANGED');drain()
check(p.byKey['17062'].recipeKnown and A:ProfessionNeed(p.byKey['17062'])==0,'learned recipe removed from outstanding items')
A.db.nativeRecipes={};A:Event('SPELLS_CHANGED');drain()
BAGS[-1]={{id=17062,count=1}};A:Event('BANKFRAME_OPENED');drain()
check(A:ProfessionNeed(p.byKey['17062'])==0,'banked recipe credited')
BAGS[-1]={};A:Event('PLAYERBANKSLOTS_CHANGED');drain()
check(A:ProfessionNeed(p.byKey['17062'])==1,'bank withdrawal changes need')
p.acquired['17062']=1
A:LoadProfessionSelection()
check(A:ProfessionNeed(p.byKey['17062'])==0,'refresh preserves confirmed purchase before delivery')
BAGS[0]={{id=17062,count=1}};A:Event('BAG_UPDATE');drain()
check(not p.acquired['17062'] and A:ProfessionNeed(p.byKey['17062'])==0,'collected book counted once')
BAGS[0]={};known[20916]=true;A:Event('BAG_UPDATE');A:Event('SPELLS_CHANGED');drain()
check(A:ProfessionNeed(p.byKey['17062'])==0,'consumed book stays satisfied when learned')
skill=225;A:Event('CHAT_MSG_SKILL');drain()
check(not p.byKey['17062'] and tonumber(p.start:GetText())==225,'skill advance removes past step')
p.start.scripts.OnEditFocusGained(p.start);p.start:SetText('175');p.start.scripts.OnEditFocusLost(p.start)
A:Event('CHAT_MSG_SKILL');drain()
check(p.byKey['17062'] and tonumber(p.start:GetText())==175,'manual preview survives events')
p.guideButton.scripts.OnClick()
check(guide.manual and tonumber(guide.skill:GetText())==175,'AH preview transferred to guide')
p.detectButton.scripts.OnClick()
check(not p.manualSkill and not p.byKey['17062'],'refresh restores detected progress')

-- One remaining recipe through the real price scan, preparation and buy callback.
skill=175;known={};A:Event('CHAT_MSG_SKILL');drain()
BAGS[0]={}
for _,r in ipairs(p.materials) do
 if r.key~='17062' then table.insert(BAGS[0],{id=r.itemId,count=r.quantity}) end
end
A:Event('BAG_UPDATE');drain()
p.extra:SetText('5')
LIST={offer(17062,2,50),offer(17062,1,80)};TOTAL=2
p.quoteButton.scripts.OnClick();readyPage();drain()
check(p.quote and #p.quote.plans==1 and p.quote.cost==80 and p.quote.plans[1].quantity==1,'scan quotes one book even with extra allowed')
known[20916]=true;A:Event('SPELLS_CHANGED');drain()
check(not p.quote and not A.scan and not A.procurement,'learning after pricing releases obsolete quote')
known[20916]=false;A:Event('SPELLS_CHANGED');drain()
p.quoteButton.scripts.OnClick();drain()
if A.scan then readyPage();drain() end
p.buyButton.scripts.OnClick();readyPage();drain()
check(A.readyBuy and A.readyBuy.row.key=='17062','purchase queue prepared the actual book')
p.buyButton.scripts.OnClick()
check(CALLS.buy and CALLS.buy[3]==80,'native buyout uses book price')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
check(A:ProfessionNeed(p.byKey['17062'])==0,'confirmed book no longer missing')

-- Losing or using ordinary stock must increase the missing quantity immediately.
local material
for _,r in ipairs(p.materials) do if not r.bookSpell then material=r;break end end
BAGS[0]={}
A:Event('BAG_UPDATE');drain()
check(material and A:ProfessionNeed(p.byKey[material.key])==material.quantity,'used materials no longer stuck at initial inventory')
skill=450;A:Event('CHAT_MSG_SKILL');drain()
check(#p.materials==0,'completed route has no purchases')
-- Both actual Cooking routes, with uncached item names and no materials purchased.
p.quote=nil;known={};BAGS[0]={};BAGS[-1]={}
A:SnapshotBags(false);A:SnapshotBags(true)
skill=300;p.route:SetValue('185');A:LoadProfessionSelection()
local full=A:ProfessionQuoteEntries(p.materials)
check(full[1].key=='27688' and full[2].key=='27693' and not full[3].bookSpell,'bulk plan puts both vendor books first')
A.db.settings.professionVendor=true
check(not A:ProfessionAuctionMaterial(p.byKey['43036']),'vendor-material opt-in cannot buy Dragonfin Filet recipe')
A.selectedView='Professions';A.selected=p.byKey['43036'];p.guideButton.scripts.OnClick()
check(guide.selectedSpell==57442 and #guide.vendors>0 and guide.vendors[1].source.kind=='vendor','selected bound recipe locates its vendor')
guide:Hide()
A.db.settings.professionVendor=false;A.professionScanCache={}
local originalInfo=GetItemInfo
function GetItemInfo(id,...)
 if id=='item:27688' then return nil end
 return originalInfo(id,...)
end
p.bookScan.scripts.OnClick()
check(#A.procurement.entries==2 and A.scan.query.name=='Recipe: Ravager Dog','recipe scan queries the teaching book with a cold cache')
GetItemInfo=originalInfo
LIST={offer(27688,1,300),offer(27688,1,80)};TOTAL=2;readyPage();drain()
check(A.scan and A.scan.query.key=='27693','second route book queried despite missing reagents')
LIST={};TOTAL=0;readyPage();drain()
check(p.quote.booksOnly and not p.quote.complete and #p.quote.plans==1 and p.quote.plans[1].cost==80 and p.quote.unavailable['27693'],'missing Talbuk book preserves cheapest Ravager offer')
A:RenderProfessions()
check(not p.buyButton.disabled and p.buyButton:GetText():find('Receptek',1,true),'book-only price enables dedicated purchase')
LIST={offer(27688,1,80)};TOTAL=1;CALLS.buy=nil
p.buyButton.scripts.OnClick();readyPage();drain()
check(A.readyBuy.row.key=='27688','book-only purchase verifies the actual recipe')
p.buyButton.scripts.OnClick()
check(CALLS.buy and CALLS.buy[3]==80,'book-only purchase calls native buyout at verified price')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
check(A:ProfessionNeed(p.byKey['27688'])==0,'confirmed recipe purchase is not queued again')
if A.procurement then A:StopSearch();drain() end
-- On the default bulk path an incomplete reagent response must not erase a valid book quote.
A.professionScanCache={};p.quote=nil;BAGS[0]={}
A.db.settings.professionFarm=true
local missingReagent='27674'
for _,r in ipairs(p.materials) do
 if r.key~='27693' and r.key~=missingReagent then BAGS[0][#BAGS[0]+1]={id=r.itemId,count=r.quantity} end
end
A:SnapshotBags(false);A:RefreshProfessionProgress()
p.quoteButton.scripts.OnClick();check(A.scan.query.key=='27693','bulk path also searches the missing Talbuk Steak recipe first')
LIST={offer(27693,1,120)};TOTAL=1;readyPage();drain()
check(A.scan and A.scan.query.key==missingReagent,'bulk path continues on to the missing reagent')
LIST={{name='unloaded row'}};TOTAL=1
A:ScanTick();A:Event('AUCTION_ITEM_LIST_UPDATE');advance(6);A:ScanTick();advance(.25);A:ScanTick();drain()
check(p.quote and p.quote.unverified[missingReagent] and not p.quote.unavailable[missingReagent] and not p.quote.complete,'partial reagent response stays unverified')
check(#p.quote.plans==1 and p.quote.plans[1].entry.key=='27693' and p.quote.cost==120,'verified book survives incomplete material query')
LIST={offer(27693,1,120)};TOTAL=1;CALLS.buy=nil
p.buyButton.scripts.OnClick();readyPage();drain();p.buyButton.scripts.OnClick()
check(CALLS.buy and CALLS.buy[3]==120,'regular profession purchase still buys the verified book')
A:TradingEvent('CHAT_MSG_SYSTEM',ERR_AUCTION_BID_PLACED);drain()
check(not A.procurement and A.operationResult.state=='partial','technical failure ends without invented purchases or a retry loop')
p.bookScan.scripts.OnClick()
check(not A.scan and not A.procurement and not p.quote,'no missing AH recipes starts no scan and clears obsolete quote')
return checks
